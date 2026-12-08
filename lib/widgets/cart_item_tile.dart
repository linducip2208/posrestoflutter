import 'package:flutter/material.dart';

import '../l10n/s.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common/quantity_stepper.dart';

/// Baris item keranjang: nama (+varian), harga, kuantitas, diskon per item,
/// catatan dapur + modifier resto.
class CartItemTile extends StatefulWidget {
  final CartItem item;
  final int index;
  final Function(int, int) onQuantityChanged;
  final Function(int, double) onDiscountChanged;
  final VoidCallback onRemove;
  final Function(int, String?)? onNoteChanged;

  /// Dipanggil saat kasir menekan ikon ubah modifier (hanya bila produk
  /// punya grup modifier resmi).
  final VoidCallback? onEditModifiers;

  const CartItemTile({
    super.key,
    required this.item,
    required this.index,
    required this.onQuantityChanged,
    required this.onDiscountChanged,
    required this.onRemove,
    this.onNoteChanged,
    this.onEditModifiers,
  });

  @override
  State<CartItemTile> createState() => _CartItemTileState();
}

class _CartItemTileState extends State<CartItemTile> {
  bool _showDiscount = false;
  late final TextEditingController _discountCtrl;

  @override
  void initState() {
    super.initState();
    _discountCtrl = TextEditingController(
      text: _formatPercent(widget.item.discountPercent),
    );
  }

  @override
  void didUpdateWidget(covariant CartItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.discountPercent != widget.item.discountPercent &&
        _discountCtrl.text != _formatPercent(widget.item.discountPercent)) {
      _discountCtrl.text = _formatPercent(widget.item.discountPercent);
    }
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    super.dispose();
  }

  String _formatPercent(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  Future<void> _editNote(BuildContext context) async {
    final ctrl = TextEditingController(text: widget.item.note ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Catatan item', style: TextStyle(fontSize: 15)),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'mis. tanpa bawang, level 3',
            isDense: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, ctrl.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null) {
      widget.onNoteChanged?.call(
        widget.index,
        result.isEmpty ? null : result,
      );
      if (context.mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final hasDiscount = item.discountPercent > 0;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item.variant != null)
                        Text(
                          '${S.t(context, 'Varian')}: ${item.variant!.name}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (item.modifiers.isNotEmpty)
                        Text(
                          item.modifiers
                              .map((m) => '+${m.name} (${Fmt.rupiah(m.price)})')
                              .join(', '),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: const Color(0xFFB45309),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (item.note?.isNotEmpty == true)
                        Text(
                          '↳ ${item.note!}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onRemove,
                  tooltip: S.t(context, 'Hapus item'),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  visualDensity: VisualDensity.compact,
                  color: AppColors.error,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Fmt.rupiah(item.unitPrice)} × ${item.quantity}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                      Text(
                        Fmt.rupiah(item.subtotal),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      setState(() => _showDiscount = !_showDiscount),
                  tooltip: S.t(context, 'Diskon item'),
                  icon: Icon(
                    Icons.percent,
                    size: 16,
                    color: hasDiscount ? AppColors.error : null,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                if (widget.onNoteChanged != null)
                  IconButton(
                    onPressed: () => _editNote(context),
                    tooltip: 'Catatan dapur',
                    icon: Icon(
                      Icons.note_alt_outlined,
                      size: 16,
                      color: (item.note?.isNotEmpty == true)
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                if (widget.onEditModifiers != null &&
                    item.product.hasModifiers)
                  IconButton(
                    onPressed: widget.onEditModifiers,
                    tooltip: S.t(context, 'Ubah modifier'),
                    icon: Icon(
                      Icons.tune_outlined,
                      size: 16,
                      color: item.modifiers.isNotEmpty
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                QuantityStepper(
                  value: item.quantity,
                  min: 0,
                  max: CartProvider.maxQuantity,
                  compact: true,
                  onChanged: (qty) =>
                      widget.onQuantityChanged(widget.index, qty),
                ),
              ],
            ),
            if (_showDiscount) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text(
                    '${S.t(context, 'Diskon')} (%)',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 72,
                    height: 34,
                    child: TextField(
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 0,
                        ),
                        suffixText: '%',
                        isDense: true,
                      ),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 12),
                      controller: _discountCtrl,
                      onChanged: (v) {
                        final pct = (double.tryParse(v) ?? 0)
                            .clamp(0, 100)
                            .toDouble();
                        widget.onDiscountChanged(widget.index, pct);
                      },
                    ),
                  ),
                  const Spacer(),
                  if (hasDiscount)
                    Text(
                      '-${Fmt.rupiah(item.discountAmount)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

