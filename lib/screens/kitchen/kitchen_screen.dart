import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/resto.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// KDS sederhana: daftar order aktif dengan status dapur.
/// Mengandalkan field `kitchen_status` bila backend resto mengirimnya;
/// bila tidak ada, tampilkan order terbaru sebagai "Baru".
class KitchenScreen extends StatefulWidget {
  const KitchenScreen({super.key});

  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final outletId = context.read<AuthProvider>().currentOutletId;
      context.read<OrderProvider>().fetchTodayOrders(outletId: outletId);
    });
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

  @override
  Widget build(BuildContext context) {
    final op = context.watch<OrderProvider>();
    final orders = op.orders
        .where((o) => o.orderStatus != 'cancelled' && o.orderStatus != 'done')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dapur (KDS)'),
        actions: [
          IconButton(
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

