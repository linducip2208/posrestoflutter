import 'package:flutter/material.dart';

import '../models/resto.dart';
import '../services/api_service.dart';

/// Daftar meja resto. Graceful: bila backend belum punya `/tables`,
/// provider mengembalikan daftar kosong tanpa error fatal — UI tetap jalan
/// dengan mode input nomor meja manual.
class TableProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<RestoTable> _tables = [];
  bool _isLoading = false;
  String? _error;

  List<RestoTable> get tables => List.unmodifiable(_tables);
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get occupiedCount =>
      _tables.where((t) => t.status == TableStatus.occupied).length;
  int get availableCount =>
      _tables.where((t) => t.status == TableStatus.available).length;

  Future<void> fetchTables({int? outletId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.get(
        '/tables',
        query: {'outlet_id': outletId?.toString()},
      );
      final dynamic data = response is Map
          ? (response['data'] ?? response['tables'] ?? response)
          : response;
      if (data is List) {
        _tables = data
            .whereType<Map<String, dynamic>>()
            .map(RestoTable.fromJson)
            .toList();
      } else {
        _tables = [];
      }
    } on ApiException catch (e) {
      // 404 = backend retail lama belum punya endpoint meja → bukan error fatal.
      if (e.statusCode == 404) {
        _tables = [];
        _error = null;
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Gagal memuat meja.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateStatus(int tableId, TableStatus status) async {
    try {
      await _api.post('/tables/$tableId/status', body: {'status': status.value});
      final i = _tables.indexWhere((t) => t.id == tableId);
      if (i >= 0) {
        final t = _tables[i];
        _tables[i] = RestoTable(
          id: t.id,
          number: t.number,
          name: t.name,
          capacity: t.capacity,
          status: status,
          currentOrderId: t.currentOrderId,
          sessionId: t.sessionId,
        );
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Pindah sesi meja aktif ke meja lain (backend: transfer sesi + order).
  /// Return false bila server menolak (mis. sesi tidak valid).
  Future<bool> transferSession(int sessionId, int targetTableId) async {
    try {
      await _api.post(
        '/resto/sessions/$sessionId/transfer',
        body: {'dining_table_id': targetTableId},
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

