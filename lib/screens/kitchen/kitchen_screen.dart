import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/s.dart';
import '../../models/resto.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// KDS sederhana: daftar order aktif dengan status dapur.
/// BUKAN realtime: refresh otomatis 30 detik (jeda saat aplikasi di
/// background) + pull-to-refresh + tombol refresh manual.
class KitchenScreen extends StatefulWidget {
  const KitchenScreen({super.key});

  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen>
    with WidgetsBindingObserver {
  /// Interval refresh otomatis KDS (hemat: berhenti saat background).
  static const _refreshInterval = Duration(seconds: 30);
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
      _startAutoRefresh();
    });
  }

  @override
  void dispose() {
    _stopAutoRefresh();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      _refresh();
      _startAutoRefresh();
    } else {
      _stopAutoRefresh();
    }
  }

  void _startAutoRefresh() {
    _stopAutoRefresh();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) => _refresh());
  }

  void _stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  void _refresh() {
    if (!mounted) return;
    final outletId = context.read<AuthProvider>().currentOutletId;
    unawaited(
      context.read<OrderProvider>().fetchTodayOrders(outletId: outletId),
    );
  }

  Color _tone(String? s) {
    switch (s) {
      case KitchenStatus.cooking:
        return AppColors.warning;
      case KitchenStatus.ready:
        return AppColors.success;
      case KitchenStatus.served:
        return Colors.grey;
      default:
        return AppColors.primary;
    }
  }

  String? _nextStatus(String ks) {
    switch (ks) {
      case KitchenStatus.newest:
        return KitchenStatus.cooking;
      case KitchenStatus.cooking:
        return KitchenStatus.ready;
      case KitchenStatus.ready:
        return KitchenStatus.served;
      default:
        return null;
    }
  }

  String _nextLabel(String? next) {
    switch (next) {
      case KitchenStatus.cooking:
        return 'Mulai Masak';
      case KitchenStatus.ready:
        return 'Siap Saji';
      case KitchenStatus.served:
        return 'Tandai Disajikan';
      default:
        return 'Lanjut';
    }
  }

  int _rank(String ks) {
    switch (ks) {
      case KitchenStatus.newest:
        return 0;
      case KitchenStatus.cooking:
        return 1;
      case KitchenStatus.ready:
        return 2;
      default:
        return 3;
    }
  }

  Future<void> _advance(BuildContext context, int orderId, String next) async {
    final ok = await context.read<OrderProvider>().updateKitchenStatus(
      orderId,
      next,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Status dapur → ${KitchenStatus.label(next)}.'
              : 'Backend belum dukung status dapur (tampil lokal dibatalkan).',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final op = context.watch<OrderProvider>();
    final orders = op.orders
        .where((o) => o.orderStatus != 'cancelled' && o.orderStatus != 'done')
        .toList()
      ..sort((a, b) => _rank(
        a.kitchenStatus ?? KitchenStatus.newest,
      ).compareTo(_rank(b.kitchenStatus ?? KitchenStatus.newest)));

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(context, 'Dapur (KDS)')),
        actions: [
          IconButton(
            tooltip: S.t(context, 'Muat ulang'),
            icon: const Icon(Icons.refresh),
            onPressed: () => op.fetchTodayOrders(
              outletId: context.read<AuthProvider>().currentOutletId,
            ),
          ),
        ],
      ),
      body: op.isLoading && orders.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  op.error ?? 'Tidak ada order aktif di dapur.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => op.fetchTodayOrders(
                outletId: context.read<AuthProvider>().currentOutletId,
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: orders.length,
                itemBuilder: (_, i) {
                  final o = orders[i];
                  final ks = o.kitchenStatus ?? KitchenStatus.newest;
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  o.tableNumber != null &&
                                          o.tableNumber!.isNotEmpty
                                      ? 'Meja ${o.tableNumber} · ${o.orderNumber}'
                                      : o.orderNumber,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _tone(ks).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  KitchenStatus.label(ks),
                                  style: TextStyle(
                                    color: _tone(ks),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${o.orderType} · ${Fmt.dateTime(o.createdAt)}${o.note != null && o.note!.isNotEmpty ? ' · ${o.note}' : ''}',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          const Divider(),
                          for (final it in (o.items ?? []))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Text(
                                    '${it.quantity}x ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${it.productName}${it.variantName != null ? ' (${it.variantName})' : ''}${it.note != null && it.note!.isNotEmpty ? '\n↳ ${it.note}' : ''}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_nextStatus(ks) != null)
                            Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.sm),
                              child: SizedBox(
                                width: double.infinity,
                                child: FilledButton.tonalIcon(
                                  onPressed: () => _advance(
                                    context,
                                    o.id,
                                    _nextStatus(ks)!,
                                  ),
                                  icon: const Icon(Icons.arrow_forward, size: 16),
                                  label: Text(_nextLabel(_nextStatus(ks))),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

