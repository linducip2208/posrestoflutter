import 'package:flutter/material.dart';

import '../l10n/s.dart';
import '../models/product.dart';
import '../models/resto.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Bottom sheet pemilih modifier resmi (ID opsi backend).
///
/// Aturan: grup wajib minimal 1 pilihan; single/max-1 = radio;
/// multiple = checkbox dengan batas max_select. Return null bila batal.
class ModifierPickerSheet extends StatefulWidget {
  final Product product;
  final ProductVariant? variant;

  /// Pilihan awal (untuk ubah modifier di keranjang).
  final List<ItemModifier>? initial;

  const ModifierPickerSheet({
    super.key,
    required this.product,
    this.variant,
    this.initial,
  });

  static Future<List<ItemModifier>?> show(
    BuildContext context,
    Product product, {
    ProductVariant? variant,
    List<ItemModifier>? initial,
  }) {
    return showModalBottomSheet<List<ItemModifier>>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => ModifierPickerSheet(
        product: product,
        variant: variant,
        initial: initial,
      ),
    );
  }

  @override
  State<ModifierPickerSheet> createState() => _ModifierPickerSheetState();
}

class _ModifierPickerSheetState extends State<ModifierPickerSheet> {
  /// optionId -> dipilih.
  late final Set<int> _selected = {
    for (final m in widget.initial ?? const <ItemModifier>[])
      if (m.id != null) m.id!,
  };
  String? _error;

  double get _totalDelta {
    var sum = 0.0;
    for (final g in widget.product.modifierGroups) {
      for (final o in g.options) {
        if (_selected.contains(o.id)) sum += o.priceDelta;
      }
    }
    return sum;
  }

  void _toggle(ModifierGroup group, ModifierOption option) {
    setState(() {
      _error = null;
      if (_selected.contains(option.id)) {
        _selected.remove(option.id);
        return;
      }
      if (group.singleChoice) {
        _selected.removeWhere(
          (id) => group.options.any((o) => o.id == id),
        );
        _selected.add(option.id);
        return;
      }
      final inGroup = group.options.where((o) => _selected.contains(o.id));
      if (group.maxSelect > 0 && inGroup.length >= group.maxSelect) {
        _error = S.tn(
          context,
          'Maksimal {n} pilihan untuk {g}.',
          {'n': '${group.maxSelect}', 'g': group.name},
        );
        return;
      }
      _selected.add(option.id);
    });
  }

  List<ItemModifier> _buildResult() {
    final out = <ItemModifier>[];
    for (final g in widget.product.modifierGroups) {
      for (final o in g.options) {
        if (_selected.contains(o.id)) {
          out.add(ItemModifier(id: o.id, name: o.name, price: o.priceDelta));
        }
      }
    }
    return out;
  }

  String? _validate() {
    for (final g in widget.product.modifierGroups) {
      final count = g.options.where((o) => _selected.contains(o.id)).length;
      if (count < g.minSelect) {
        return S.tn(
          context,
          'Grup {g} wajib dipilih.',
          {'g': g.name},
        );
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = widget.variant != null && widget.variant!.sellingPrice > 0
        ? widget.variant!.sellingPrice
        : widget.product.sellingPrice;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 16),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    S.t(context, 'Pilih modifier'),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                children: [
                  for (final g in widget.product.modifierGroups) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.sm,
                        bottom: 2,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              g.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: g.required
                                  ? AppColors.errorSoft
                                  : AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Text(
                              g.required
                                  ? S.t(context, 'Wajib')
                                  : S.t(context, 'Opsional'),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: g.required
                                    ? AppColors.error
                                    : AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final o in g.options)
                      CheckboxListTile(
                        value: _selected.contains(o.id),
                        onChanged: (_) => _toggle(g, o),
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          o.name,
                          style: const TextStyle(fontSize: 13),
                        ),
                        subtitle: o.priceDelta > 0
                            ? Text(
                                '+${Fmt.rupiah(o.priceDelta)}',
                                style: const TextStyle(fontSize: 11.5),
                              )
                            : null,
                      ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _error!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: FilledButton(
                onPressed: () {
                  final err = _validate();
                  if (err != null) {
                    setState(() => _error = err);
                    return;
                  }
                  Navigator.pop(context, _buildResult());
                },
                child: Text(
                  '${S.t(context, 'Tambah ke keranjang')} · ${Fmt.rupiah(base + _totalDelta)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
