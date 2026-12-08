import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/s.dart';
import '../../models/resto.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/table_provider.dart';
import '../../theme/app_theme.dart';

/// Denah meja sederhana: pilih meja untuk order dine-in aktif.
/// Bila backend belum punya `/tables`, sediakan input nomor manual.
class TableSelectionScreen extends StatefulWidget {
  const TableSelectionScreen({super.key});

  @override
  State<TableSelectionScreen> createState() => _TableSelectionScreenState();
}

class _TableSelectionScreenState extends State<TableSelectionScreen> {
  final _manualCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final outletId = context.read<AuthProvider>().currentOutletId;
      context.read<TableProvider>().fetchTables(outletId: outletId);
    });
  }

  @override
  void dispose() {
    _manualCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(TableStatus s) {
    switch (s) {
      case TableStatus.available:
        return AppColors.success;
      case TableStatus.occupied:
        return AppColors.error;
      case TableStatus.reserved:
        return AppColors.warning;
      case TableStatus.dirty:
        return Colors.grey;
    }
  }

  IconData _statusIcon(TableStatus s) {
    switch (s) {
      case TableStatus.available:
        return Icons.table_restaurant_outlined;
      case TableStatus.occupied:
        return Icons.people;
      case TableStatus.reserved:
        return Icons.event_seat_outlined;
      case TableStatus.dirty:
        return Icons.cleaning_services_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tables = context.watch<TableProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Meja')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Nomor meja manual (mis. 12)',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: () {
                    final v = _manualCtrl.text.trim();
                    if (v.isEmpty) return;
                    cart.setTable(
                      RestoTable(id: 0, number: v, status: TableStatus.occupied),
                    );
                    cart.setOrderType(RestoOrderType.dineIn);
                    Navigator.pop(context);
                  },
                  child: const Text('Pakai'),
                ),
              ],
            ),
          ),
          if (cart.table != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Chip(
                avatar: const Icon(Icons.table_restaurant, size: 16),
                label: Text('Aktif: ${cart.table!.displayName}'),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  cart.setTable(null);
                  setState(() {});
                },
              ),
            ),
          Expanded(
            child: tables.isLoading
                ? const Center(child: CircularProgressIndicator())
                : tables.tables.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        'Belum ada data meja dari server.\nGunakan nomor manual di atas.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () => tables.fetchTables(
                      outletId: context.read<AuthProvider>().currentOutletId,
                    ),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 160,
                            mainAxisExtent: 120,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                          ),
                      itemCount: tables.tables.length,
                      itemBuilder: (_, i) {
                        final t = tables.tables[i];
                        final color = _statusColor(t.status);
                        final selected = cart.table?.id == t.id && t.id != 0;
                        return Card(
                          color: selected
                              ? Theme.of(
                                  context,
                                ).colorScheme.primaryContainer
                              : null,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            onTap: () {
                              cart.setTable(t);
                              cart.setOrderType(RestoOrderType.dineIn);
                              Navigator.pop(context);
                            },
                            onLongPress: () => _changeStatus(context, t),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _statusIcon(t.status),
                                    color: color,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    t.displayName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${t.status.label} · ${t.capacity} pax',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, RestoTable t) async {
    final provider = context.read<TableProvider>();
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (s) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Status ${t.displayName}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final s in TableStatus.values)
              ListTile(
                leading: Icon(_statusIcon(s)),
                title: Text(s.label),
                trailing: s == t.status ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, 'status:${s.value}'),
              ),
            if (t.sessionId != null)
              ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(S.t(context, 'Pindah meja (sesi aktif)')),
                onTap: () => Navigator.pop(context, 'transfer'),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    if (action == 'transfer' && t.sessionId != null) {
      await _transferTable(context, t);
      return;
    }
    final status = TableStatus.fromValue(action.split(':').last);
    final ok = await provider.updateStatus(t.id, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${t.displayName} → ${status.label}.'
              : S.tn(context, 'Backend belum dukung status meja.'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Pindah sesi meja aktif ke meja tujuan (transfer sesi + order).
  Future<void> _transferTable(BuildContext context, RestoTable from) async {
    final provider = context.read<TableProvider>();
    final targets = provider.tables
        .where((t) => t.id != from.id && t.status == TableStatus.available)
        .toList();
    if (targets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.tn(context, 'Tidak ada meja kosong tujuan.')),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    final target = await showModalBottomSheet<RestoTable>(
      context: context,
      builder: (s) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                S.t(context, 'Pindah ke meja'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: targets.length,
                itemBuilder: (_, i) {
                  final t = targets[i];
                  return ListTile(
                    leading: const Icon(Icons.table_restaurant_outlined),
                    title: Text(t.displayName),
                    subtitle: Text('${t.status.label} · ${t.capacity} pax'),
                    onTap: () => Navigator.pop(context, t),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (target == null || !context.mounted || from.sessionId == null) return;
    final ok = await provider.transferSession(from.sessionId!, target.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? S.tn(context, '{from} dipindah ke {to}.', {
                  'from': from.displayName,
                  'to': target.displayName,
                })
              : S.tn(context, 'Pindah meja gagal. Coba lagi.'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    if (ok && context.mounted) {
      await provider.fetchTables(
        outletId: context.read<AuthProvider>().currentOutletId,
      );
    }
  }
}

