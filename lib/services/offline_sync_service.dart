import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'api_service.dart';

class OfflineSyncService {
  static final OfflineSyncService _instance = OfflineSyncService._();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._();

  Database? _db;
  bool _isOnline = true;
  final List<void Function(bool)> _listeners = [];

  bool get isOnline => _isOnline;

  /// Sesi aktif (diatur AuthProvider saat login/ganti outlet, dibersihkan
  /// saat logout). Dipakai untuk menandai + memfilter cache/antrean agar
  /// data tidak tercampur antar user/outlet.
  int? _sessionUserId;
  int? _sessionOutletId;

  void setSession({int? userId, int? outletId}) {
    if (userId != null) _sessionUserId = userId;
    if (outletId != null) _sessionOutletId = outletId;
  }

  void clearSession() {
    _sessionUserId = null;
    _sessionOutletId = null;
  }

  /// Cache daftar metode pembayaran (per outlet, bukan global).
  /// Dipakai PaymentDialog saat offline agar kasir tetap bisa checkout
  /// dan transaksi masuk antrean kirim.
  Future<void> cachePaymentMethods(
    List<Map<String, dynamic>> methods, {
    int? outletId,
    int? userId,
  }) async {
    if (_db == null || methods.isEmpty) return;
    final oid = outletId ?? _sessionOutletId;
    final uid = userId ?? _sessionUserId;
    final batch = _db!.batch();
    // Hapus hanya baris scope ini (jangan sapu outlet lain).
    if (oid == null) {
      batch.delete('payment_methods');
    } else {
      batch.delete('payment_methods', where: 'outlet_id = ?', whereArgs: [oid]);
    }
    for (final m in methods) {
      batch.insert('payment_methods', {
        'id': _int(m['id']),
        'outlet_id': oid,
        'user_id': uid,
        'name': m['name']?.toString(),
        'code': m['code']?.toString(),
        'type': m['type']?.toString(),
        'updated_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedPaymentMethods({
    int? outletId,
  }) async {
    if (_db == null) return [];
    final oid = outletId ?? _sessionOutletId;
    final rows = oid == null
        ? await _db!.query('payment_methods', orderBy: 'id ASC')
        : await _db!.query(
            'payment_methods',
            where: 'outlet_id = ? OR outlet_id IS NULL',
            whereArgs: [oid],
            orderBy: 'id ASC',
          );
    return rows
        .map(
          (r) => {
            'id': r['id'],
            'name': r['name'],
            'code': r['code'],
            'type': r['type'],
          },
        )
        .toList();
  }

  void addListener(void Function(bool) callback) {
    _listeners.add(callback);
  }

  void removeListener(void Function(bool) callback) {
    _listeners.remove(callback);
  }

  static const int _maxAttempts = 10;

  /// [databasePath] hanya diisi di test (mis. inMemoryDatabasePath) supaya
  /// database terisolasi dari data aplikasi.
  Future<void> init({String? databasePath}) async {
    final dbPath =
        databasePath ??
        p.join(await databaseFactory.getDatabasesPath(), 'pos_offline.db');
    _db = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 7,
        onCreate: (db, version) async {
          await db.execute('''
        CREATE TABLE products (
          id INTEGER PRIMARY KEY,
          outlet_id INTEGER,
          name TEXT, sku TEXT, barcode TEXT,
          selling_price REAL, current_stock INTEGER,
          image TEXT, category_name TEXT,
          is_available INTEGER DEFAULT 1,
          station TEXT,
          updated_at TEXT
        )
      ''');
          await db.execute('''
        CREATE TABLE product_variants (
          id INTEGER PRIMARY KEY,
          product_id INTEGER,
          outlet_id INTEGER,
          name TEXT, sku TEXT, barcode TEXT,
          selling_price REAL, current_stock INTEGER,
          updated_at TEXT
        )
      ''');
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_pv_outlet_barcode ON product_variants(outlet_id, barcode)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_products_outlet ON products(outlet_id)',
          );
          await _createOrdersTable(db);
          await _createPaymentMethodsTable(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await _createOrdersTable(db);
          }
          if (oldVersion < 3) {
            await _upgradeProductsV3(db);
          }
          if (oldVersion < 4) {
            await _upgradeOrdersV4(db);
          }
          if (oldVersion < 5) {
            await _createPaymentMethodsTable(db);
          }
          if (oldVersion < 6) {
            await _upgradeProductsV6(db);
          }
          if (oldVersion < 7) {
            await _upgradeV7(db);
          }
        },
      ),
    );

    try {
      final connectivity = Connectivity();
      _isOnline = await _checkConnectivity();
      connectivity.onConnectivityChanged.listen((results) async {
        final wasOffline = !_isOnline;
        _isOnline = await _checkConnectivity();
        _notifyListeners();
        if (wasOffline && _isOnline) {
          await syncPendingOrders();
        }
      }, onError: (_) {});
    } catch (_) {
      // Plugin connectivity tidak tersedia (unit test / platform tanpa plugin):
      // asumsikan online — fallback offline tetap bekerja via ApiNetworkException.
      _isOnline = true;
    }
  }

  Future<bool> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  void _notifyListeners() {
    // Iterasi atas salinan: listener boleh melepas dirinya sendiri, dan
    // error dari satu listener (mis. widget yang sudah di-dispose) tidak
    // boleh menembus ke pemanggil atau memblokir listener lain.
    for (final cb in List.of(_listeners)) {
      try {
        cb(_isOnline);
      } catch (_) {
        // Sengaja diabaikan: listener basi / tidak relevan lagi.
      }
    }
  }

  double _num(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0;
  int _int(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

  int _isAvail(Map<String, dynamic> p) {
    final raw = p.containsKey('is_available')
        ? p['is_available']
        : p['available'];
    if (raw == null) return 1;
    if (raw is bool) return raw ? 1 : 0;
    if (raw is num) return raw != 0 ? 1 : 0;
    final s = raw.toString().toLowerCase();
    return (s == '0' || s == 'false') ? 0 : 1;
  }

  Future<void> _createPaymentMethodsTable(Database db) async {
    // v5: cache metode pembayaran agar checkout offline tetap bisa
    // memilih metode (payload antrean memakai id yang sama).
    // v7: kolom outlet/user agar cache tidak tercampur antar outlet/akun.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payment_methods (
        id INTEGER PRIMARY KEY,
        outlet_id INTEGER,
        user_id INTEGER,
        name TEXT, code TEXT, type TEXT,
        updated_at TEXT
      )
    ''');
  }

  Future<void> _upgradeV7(Database db) async {
    // v7: tandai antrean + cache pembayaran dengan user/outlet.
    // Tanpa DELETE — antrean lama (kolom NULL = scope tak dikenal) tetap
    // tersinkron seperti sebelumnya.
    final orderCols = await db.rawQuery('PRAGMA table_info(offline_orders)');
    final orderNames = orderCols.map((c) => c['name'] as String).toSet();
    if (!orderNames.contains('user_id')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN user_id INTEGER',
      );
    }
    if (!orderNames.contains('outlet_id')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN outlet_id INTEGER',
      );
    }
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_orders_owner ON offline_orders(synced, user_id, outlet_id)',
    );
    final payCols = await db.rawQuery('PRAGMA table_info(payment_methods)');
    final payNames = payCols.map((c) => c['name'] as String).toSet();
    if (!payNames.contains('outlet_id')) {
      await db.execute(
        'ALTER TABLE payment_methods ADD COLUMN outlet_id INTEGER',
      );
    }
    if (!payNames.contains('user_id')) {
      await db.execute(
        'ALTER TABLE payment_methods ADD COLUMN user_id INTEGER',
      );
    }
  }

  Future<void> _upgradeProductsV3(Database db) async {
    // v3: cache outlet-aware + tabel varian. Tanpa DELETE massal.
    final cols = await db.rawQuery('PRAGMA table_info(products)');
    final names = cols.map((c) => c['name'] as String).toSet();
    if (!names.contains('outlet_id')) {
      await db.execute('ALTER TABLE products ADD COLUMN outlet_id INTEGER');
    }
    if (!names.contains('updated_at')) {
      await db.execute('ALTER TABLE products ADD COLUMN updated_at TEXT');
    }
    await db.execute('''
      CREATE TABLE IF NOT EXISTS product_variants (
        id INTEGER PRIMARY KEY,
        product_id INTEGER,
        outlet_id INTEGER,
        name TEXT, sku TEXT, barcode TEXT,
        selling_price REAL, current_stock INTEGER,
        updated_at TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_pv_outlet_barcode ON product_variants(outlet_id, barcode)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_outlet ON products(outlet_id)',
    );
  }

  Future<void> _upgradeProductsV6(Database db) async {
    // v6: kolom resto untuk cache offline (backward-compat: default tersedia).
    final cols = await db.rawQuery('PRAGMA table_info(products)');
    final names = cols.map((c) => c['name'] as String).toSet();
    if (!names.contains('is_available')) {
      await db.execute(
        'ALTER TABLE products ADD COLUMN is_available INTEGER DEFAULT 1',
      );
    }
    if (!names.contains('station')) {
      await db.execute('ALTER TABLE products ADD COLUMN station TEXT');
    }
  }

  // Cache produk: UPSERT per baris (replace), TANPA delete massal.
  // Hasil search tidak boleh menghapus katalog yang sudah tersimpan,
  // dan cache tidak boleh tercampur antar outlet.
  Future<void> cacheProducts(
    List<Map<String, dynamic>> products, {
    required int outletId,
  }) async {
    if (_db == null) return;
    final now = DateTime.now().toIso8601String();
    final batch = _db!.batch();
    for (final p in products) {
      final pid = _int(p['id']);
      batch.insert('products', {
        'id': pid,
        'outlet_id': outletId,
        'name': p['name']?.toString(),
        'sku': p['sku']?.toString(),
        'barcode': p['barcode']?.toString(),
        'selling_price': _num(p['selling_price']),
        'current_stock': _int(p['current_stock']),
        'image': (p['image'] ?? p['image_url'])?.toString(),
        'category_name': p['category'] is Map
            ? p['category']['name']?.toString()
            : p['category_name']?.toString(),
        'is_available': _isAvail(p),
        'station': (p['station'] ?? p['kitchen_station'])?.toString(),
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      final variants = p['variants'];
      if (variants is List) {
        for (final v in variants) {
          if (v is! Map<String, dynamic>) continue;
          batch.insert('product_variants', {
            'id': _int(v['id']),
            'product_id': pid,
            'outlet_id': outletId,
            'name': v['name']?.toString(),
            'sku': v['sku']?.toString(),
            'barcode': v['barcode']?.toString(),
            'selling_price': _num(v['selling_price'] ?? p['selling_price']),
            'current_stock': _int(v['current_stock'] ?? 0),
            'updated_at': now,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
    }
    await batch.commit(noResult: true);
  }

  // Search products from local cache (selalu dibatasi outlet aktif).
  Future<List<Map<String, dynamic>>> searchProducts(
    String? query, {
    required int outletId,
  }) async {
    if (_db == null) return [];
    if (query == null || query.isEmpty) {
      return _db!.query(
        'products',
        where: 'outlet_id = ?',
        whereArgs: [outletId],
        limit: 50,
      );
    }
    return _db!.query(
      'products',
      where: 'outlet_id = ? AND (name LIKE ? OR sku LIKE ? OR barcode = ?)',
      whereArgs: [outletId, '%$query%', '%$query%', query],
      limit: 50,
    );
  }

  Future<Map<String, dynamic>?> getProductByBarcode(
    String barcode, {
    required int outletId,
  }) async {
    if (_db == null || barcode.isEmpty) return null;
    final results = await _db!.query(
      'products',
      where: 'outlet_id = ? AND barcode = ?',
      whereArgs: [outletId, barcode],
      limit: 1,
    );
    if (results.isNotEmpty) return results.first;
    // Fallback: barcode milik varian.
    final v = await _db!.query(
      'product_variants',
      where: 'outlet_id = ? AND barcode = ?',
      whereArgs: [outletId, barcode],
      limit: 1,
    );
    if (v.isEmpty) return null;
    final parent = await _db!.query(
      'products',
      where: 'id = ?',
      whereArgs: [v.first['product_id']],
      limit: 1,
    );
    if (parent.isEmpty) return null;
    return {...parent.first, ...v.first, 'id': parent.first['id']};
  }

  Future<void> _createOrdersTable(Database db) async {
    // Idempotent: aman dipanggil dari onCreate maupun onUpgrade.
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='offline_orders'",
    );
    if (tables.isEmpty) {
      await db.execute('''
        CREATE TABLE offline_orders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          client_uuid TEXT,
          user_id INTEGER,
          outlet_id INTEGER,
          payload TEXT,
          created_at TEXT,
          synced INTEGER DEFAULT 0,
          attempts INTEGER DEFAULT 0,
          last_error TEXT,
          last_attempt_at TEXT
        )
      ''');
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_orders_owner ON offline_orders(synced, user_id, outlet_id)',
      );
      return;
    }
    final cols = await db.rawQuery('PRAGMA table_info(offline_orders)');
    final names = cols.map((c) => c['name'] as String).toSet();
    if (!names.contains('client_uuid')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN client_uuid TEXT',
      );
    }
    if (!names.contains('user_id')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN user_id INTEGER',
      );
    }
    if (!names.contains('outlet_id')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN outlet_id INTEGER',
      );
    }
    if (!names.contains('attempts')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN attempts INTEGER DEFAULT 0',
      );
    }
    if (!names.contains('last_error')) {
      await db.execute('ALTER TABLE offline_orders ADD COLUMN last_error TEXT');
    }
    if (!names.contains('last_attempt_at')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN last_attempt_at TEXT',
      );
    }
  }

  Future<void> _upgradeOrdersV4(Database db) async {
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='offline_orders'",
    );
    if (tables.isEmpty) {
      await _createOrdersTable(db);
      return;
    }
    final cols = await db.rawQuery('PRAGMA table_info(offline_orders)');
    final names = cols.map((c) => c['name'] as String).toSet();
    if (!names.contains('last_attempt_at')) {
      await db.execute(
        'ALTER TABLE offline_orders ADD COLUMN last_attempt_at TEXT',
      );
    }
  }

  // Queue order for later sync. client_uuid wajib (idempotency server).
  // Antrean ditandai user/outlet agar tidak terkirim memakai akun/outlet lain.
  Future<void> queueOrder(
    Map<String, dynamic> payload, {
    int? userId,
    int? outletId,
  }) async {
    if (_db == null) return;
    await _db!.insert('offline_orders', {
      'client_uuid': payload['client_uuid']?.toString(),
      'user_id': userId ?? _sessionUserId ?? _asInt(payload['employee_id']),
      'outlet_id': outletId ?? _sessionOutletId ?? _asInt(payload['outlet_id']),
      'payload': jsonEncode(payload),
      'created_at': DateTime.now().toIso8601String(),
      'synced': 0,
    });
  }

  int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  /// Filter scope pemilik: baris legacy (kolom NULL) tetap ikut agar
  /// tidak ada antrean lama yang yatim; baris bertanda hanya ikut bila cocok.
  ({String where, List<Object?> args}) _ownerScope({
    int? userId,
    int? outletId,
  }) {
    final uid = userId ?? _sessionUserId;
    final oid = outletId ?? _sessionOutletId;
    final parts = <String>['synced = 0'];
    final args = <Object?>[];
    if (uid != null) {
      parts.add('(user_id IS NULL OR user_id = ?)');
      args.add(uid);
    }
    if (oid != null) {
      parts.add('(outlet_id IS NULL OR outlet_id = ?)');
      args.add(oid);
    }
    return (where: parts.join(' AND '), args: args);
  }

  // Backoff antar percobaan (detik) berdasar jumlah attempts.
  static const List<int> _backoffSecs = [5, 15, 30, 60, 300, 900];

  int _backoffFor(int attempts) {
    if (attempts <= 0) return 0;
    final i = attempts - 1;
    return _backoffSecs[i < _backoffSecs.length ? i : _backoffSecs.length - 1];
  }

  // Batas maksimum order per request sync-batch (kontrak backend: max 50).
  static const int maxBatchSize = 50;

  // Sync pending orders via /orders/sync-batch (idempoten via client_uuid).
  // - Dikirim per batch maksimal [maxBatchSize], di-loop sampai antrean
  //   habis atau tidak ada progres (mendukung >50 order tertunda).
  // - Hanya ditandai synced=1 jika server status created/duplicate.
  // - Batch ditolak server (mis. 422) → attempts+1 + last_error + backoff,
  //   tanpa retry tanpa henti. Jaringan mati → tanpa penalti attempts.
  // - [force=true] untuk aksi manual kasir (abaikan jendela backoff).
  Future<int> syncPendingOrders({bool force = false}) async {
    if (_db == null || !_isOnline) return 0;

    var totalSynced = 0;
    for (var round = 0; round < 10; round++) {
      final batch = await _nextPendingBatch(force: force);
      if (batch.isEmpty) break;

      final sent = await _sendBatch(batch);
      totalSynced += sent;

      if (batch.length < maxBatchSize) break; // antrean sudah habis
      if (sent == 0) break; // tidak ada progres — sisanya tunggu backoff
    }
    return totalSynced;
  }

  /// Ambil batch berikutnya (maks [maxBatchSize]) + filter jendela backoff.
  /// Hanya antrean milik sesi aktif (atau legacy tanpa tanda) yang dikirim.
  Future<List<Map<String, dynamic>>> _nextPendingBatch({
    required bool force,
  }) async {
    final scope = _ownerScope();
    var pending = await _db!.query(
      'offline_orders',
      where: '${scope.where} AND attempts < $_maxAttempts',
      whereArgs: scope.args,
      orderBy: 'id ASC',
      limit: maxBatchSize,
    );
    if (pending.isEmpty) return [];

    if (!force) {
      final now = DateTime.now();
      pending = pending.where((o) {
        final attempts = (o['attempts'] as int?) ?? 0;
        final last = o['last_attempt_at']?.toString();
        if (attempts <= 0 || last == null || last.isEmpty) return true;
        final lastAt = DateTime.tryParse(last);
        if (lastAt == null) return true;
        return now.difference(lastAt).inSeconds >= _backoffFor(attempts);
      }).toList();
    }
    return pending;
  }

  /// Kirim satu batch. Return jumlah order yang berhasil (created/duplicate).
  Future<int> _sendBatch(List<Map<String, dynamic>> pending) async {
    final entries = <Map<String, dynamic>>[];
    for (final order in pending) {
      try {
        entries.add(
          Map<String, dynamic>.from(jsonDecode(order['payload'] as String)),
        );
      } catch (_) {
        await _db!.update(
          'offline_orders',
          {'attempts': _maxAttempts, 'last_error': 'Payload rusak'},
          where: 'id = ?',
          whereArgs: [order['id']],
        );
      }
    }
    if (entries.isEmpty) return 0;

    Map<String, Map<String, dynamic>> byUuid = {};
    try {
      final res = await ApiService().post(
        '/orders/sync-batch',
        body: {'orders': entries},
      );
      final data = res is Map ? res['data'] : null;
      if (data is List) {
        for (final r in data) {
          if (r is Map) {
            byUuid[r['client_uuid']?.toString() ?? ''] =
                Map<String, dynamic>.from(r);
          }
        }
      }
    } on ApiNetworkException {
      // Jaringan mati di tengah jalan — tanpa penalti, coba lagi nanti.
      return 0;
    } catch (e) {
      // Server menolak seluruh batch (mis. 422) — tandai attempts supaya
      // tidak retry tanpa henti dan kasir bisa melihat last_error.
      for (final order in pending) {
        await _db!.update(
          'offline_orders',
          {
            'attempts': ((order['attempts'] as int?) ?? 0) + 1,
            'last_error': e.toString(),
            'last_attempt_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [order['id']],
        );
      }
      return 0;
    }

    int synced = 0;
    for (final order in pending) {
      final uuid = order['client_uuid']?.toString() ?? '';
      final r = byUuid[uuid];
      if (r != null &&
          (r['status'] == 'created' || r['status'] == 'duplicate')) {
        await _db!.update(
          'offline_orders',
          {'synced': 1, 'last_error': null},
          where: 'id = ?',
          whereArgs: [order['id']],
        );
        synced++;
      } else {
        await _db!.update(
          'offline_orders',
          {
            'attempts': ((order['attempts'] as int?) ?? 0) + 1,
            'last_error': r?['message']?.toString() ?? 'Gagal sinkron',
            'last_attempt_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [order['id']],
        );
      }
    }
    return synced;
  }

  Future<int> getPendingCount({int? userId, int? outletId}) async {
    if (_db == null) return 0;
    final scope = _ownerScope(userId: userId, outletId: outletId);
    final result = await _db!.rawQuery(
      'SELECT COUNT(*) as cnt FROM offline_orders WHERE ${scope.where}',
      scope.args,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Antrean yang sudah kehabisan percobaan (attempts >= maks) — butuh
  /// perhatian manual, bukan sekadar menunggu backoff.
  Future<int> getFailedCount({int? userId, int? outletId}) async {
    if (_db == null) return 0;
    final scope = _ownerScope(userId: userId, outletId: outletId);
    final result = await _db!.rawQuery(
      'SELECT COUNT(*) as cnt FROM offline_orders '
      'WHERE ${scope.where} AND attempts >= $_maxAttempts',
      scope.args,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getPendingOrders({
    int? userId,
    int? outletId,
  }) async {
    if (_db == null) return [];
    final scope = _ownerScope(userId: userId, outletId: outletId);
    return _db!.query(
      'offline_orders',
      where: scope.where,
      whereArgs: scope.args,
      orderBy: 'id ASC',
    );
  }

  /// Reset percobaan antrean yang gagal permanen supaya bisa dikirim ulang
  /// (mis. setelah masalah stok/koneksi diperbaiki). Return jumlah baris.
  Future<int> resetFailedAttempts({int? userId, int? outletId}) async {
    if (_db == null) return 0;
    final scope = _ownerScope(userId: userId, outletId: outletId);
    return _db!.update('offline_orders', {
      'attempts': 0,
      'last_error': null,
    }, where: '${scope.where} AND attempts >= $_maxAttempts', whereArgs: scope.args);
  }

  /// Buang satu item antrean yang tidak mungkin tersinkron (mis. produk
  /// sudah dihapus di server). Transaksi ini TIDAK tercatat di server.
  Future<void> deleteQueueItem(int id) async {
    if (_db == null) return;
    await _db!.delete(
      'offline_orders',
      where: 'id = ? AND synced = 0',
      whereArgs: [id],
    );
  }

  /// Ringkasan antrean untuk layar Sinkronisasi: jumlah + error terakhir.
  Future<Map<String, dynamic>> getQueueSummary() async {
    final pending = await getPendingCount();
    final failed = await getFailedCount();
    return {'pending': pending, 'failed': failed};
  }

  Future<void> dispose() async {
    await _db?.close();
    _db = null;
  }

  /// Hapus cache katalog lokal (produk, varian, metode bayar) — dipanggil
  /// saat logout/sesi berakhir agar data tidak terbaca akun berikutnya.
  /// Antrean order TIDAK dihapus (bertanda pemilik, hanya pemilik yang sync).
  Future<void> clearLocalCache() async {
    if (_db == null) return;
    final batch = _db!.batch();
    batch.delete('products');
    batch.delete('product_variants');
    batch.delete('payment_methods');
    await batch.commit(noResult: true);
  }
}

