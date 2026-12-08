import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/s.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/safe_parse.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/common/loading_skeleton.dart';

/// Layar finansial resto: P&L, BEP, simulasi, target harian, kesehatan.
/// SEMUA angka dari `GET /reports/intelligence` (jurnal + resep + biaya).
/// Tidak ada hitungan lokal — bila gagal, tampil error + retry.
class FinanceScreen extends StatefulWidget {
  /// Override outlet untuk pengujian (produksi: dari AuthProvider).
  final int? outletId;

  const FinanceScreen({super.key, this.outletId});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final ApiService _api = ApiService();

  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final outletId =
        widget.outletId ?? context.read<AuthProvider>().currentOutletId;
    if (outletId == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = S.tn(context, 'Pilih outlet dulu.');
      });
      return;
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final response = await _api.get(
        '/reports/intelligence',
        query: {'preset': 'month', 'outlet_id': '$outletId'},
      );
      final data = response is Map ? response['data'] : null;
      if (!mounted) return;
      if (data is! Map<String, dynamic>) {
        throw ApiException(statusCode: 500, message: 'Respons tak dikenal.');
      }
      setState(() {
        _data = data;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = S.tn(context, 'Gagal memuat laporan finansial.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(context, 'Finansial & BEP')),
        actions: [
          IconButton(
            tooltip: S.t(context, 'Muat ulang'),
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) return const LoadingSkeleton(items: 6, itemHeight: 84);
    if (_error != null) {
      return ErrorState(message: _error!, onRetry: _load);
    }
    final data = _data;
    if (data == null) {
      return EmptyState(
        icon: Icons.account_balance_outlined,
        title: S.t(context, 'Belum ada data finansial'),
        message: S.t(context, 'Buat transaksi dulu bulan ini.'),
        actionLabel: S.t(context, 'Muat ulang'),
        onAction: _load,
      );
    }
    final summary = (data['summary'] as Map?) ?? {};
    final bep = (data['bep'] as Map?) ?? {};
    final simulation = (data['simulation'] as Map?) ?? {};
    final target = (data['daily_target'] as Map?) ?? {};
    final health = (data['health'] as Map?) ?? {};

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _healthCard(theme, health),
          const SizedBox(height: AppSpacing.md),
          _sectionTitle(theme, S.t(context, 'Laba Rugi Bulan Ini')),
          const SizedBox(height: AppSpacing.sm),
          _pnlCard(theme, summary),
          const SizedBox(height: AppSpacing.md),
          _sectionTitle(theme, S.t(context, 'Titik Impas (BEP)')),
          const SizedBox(height: AppSpacing.sm),
          _bepCard(theme, bep),
          const SizedBox(height: AppSpacing.md),
          _sectionTitle(theme, S.t(context, 'Simulasi Penjualan')),
          const SizedBox(height: AppSpacing.sm),
          _simulationCard(theme, simulation),
          const SizedBox(height: AppSpacing.md),
          _sectionTitle(theme, S.t(context, 'Target Harian')),
          const SizedBox(height: AppSpacing.sm),
          _targetCard(theme, target),
          const SizedBox(height: AppSpacing.xl),
          Text(
            S.t(
              context,
              'Angka dihitung server dari jurnal, resep, dan biaya. Omzet bukan laba.',
            ),
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
    );
  }

  Widget _healthCard(ThemeData theme, Map health) {
    final status = health['status']?.toString() ?? '-';
    final alerts = health['alerts'];
    final tone = status == 'UNTUNG'
        ? AppColors.success
        : status == 'RUGI'
            ? AppColors.error
            : AppColors.warning;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: tone,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: tone,
                  ),
                ),
              ],
            ),
            if (alerts is List && alerts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              for (final a in alerts.whereType<Map>())
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, size: 15),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          a['message']?.toString() ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pnlCard(ThemeData theme, Map s) {
    double v(String k) => safeDouble(s[k]);
    return Card(
      child: Column(
        children: [
          _row(S.t(context, 'Penjualan bersih'), v('net_sales'), bold: true),
          _row(S.t(context, 'HPP (COGS)'), v('cogs')),
          _row(S.t(context, 'Laba kotor'), v('gross_profit'), bold: true),
          const Divider(height: 1),
          _row(S.t(context, 'Beban operasional'), v('opex_total')),
          _row(
            S.t(context, 'Laba operasional'),
            v('operating_profit'),
            bold: true,
            color: v('operating_profit') >= 0
                ? AppColors.success
                : AppColors.error,
          ),
          const Divider(height: 1),
          _row(
            S.t(context, 'Pajak + Service + Tip'),
            v('tax_total') + v('service_total') + v('tip_total'),
            small: true,
          ),
          _row(
            S.t(context, 'Kas bersih'),
            v('cash_net'),
            small: true,
          ),
        ],
      ),
    );
  }

  Widget _bepCard(ThemeData theme, Map b) {
    final bep = safeDouble(b['bep_rupiah']);
    final revenue = safeDouble(b['revenue']);
    final progress = safeDouble(b['progress']);
    final achieved = b['achieved'] == true;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.t(context, 'BEP bulan ini'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  Fmt.rupiah(bep),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (progress / 100).clamp(0, 1),
                minHeight: 10,
                backgroundColor: AppColors.border,
                color: achieved ? AppColors.success : AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              achieved
                  ? S.t(
                      context,
                      'Target BEP tercapai ({p}%).',
                      {'p': '$progress'},
                    )
                  : S.t(
                      context,
                      'Tercapai {p}% — kurang {s}.',
                      {
                        'p': '$progress',
                        's': Fmt.rupiah(safeDouble(b['shortage'])),
                      },
                    ),
              style: const TextStyle(fontSize: 12),
            ),
            const Divider(height: AppSpacing.lg),
            _kv(S.t(context, 'Omzet'), Fmt.rupiah(revenue)),
            _kv(
              S.t(context, 'Unit terjual / BEP'),
              '${safeInt(b['sold_units'])} / ${safeInt(b['bep_units'])}',
            ),
            _kv(S.t(context, 'Biaya tetap'), Fmt.rupiah(safeDouble(b['fixed_total']))),
            _kv(S.t(context, 'Biaya variabel'), Fmt.rupiah(safeDouble(b['variable_total']))),
            _kv(
              S.t(context, 'Margin kontribusi'),
              '${safeDouble(b['cm_ratio'])}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _simulationCard(ThemeData theme, Map sim) {
    final rows = sim['rows'];
    if (rows is! List || rows.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(S.t(context, 'Simulasi belum tersedia.')),
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    S.t(context, 'Level'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    S.t(context, 'Omzet'),
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    S.t(context, 'Laba'),
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final r in rows.whereType<Map>())
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 7,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r['level']}%',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      Fmt.rupiah(safeDouble(r['sales'])),
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      Fmt.rupiah(safeDouble(r['profit'])),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: safeDouble(r['profit']) >= 0
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  Widget _targetCard(ThemeData theme, Map t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            _kv(S.t(context, 'Omzet bulan berjalan'), Fmt.rupiah(safeDouble(t['mtd_revenue']))),
            _kv(S.t(context, 'Laju harian'), Fmt.rupiah(safeDouble(t['pace_per_day']))),
            _kv(
              S.t(context, 'Butuh per hari'),
              Fmt.rupiah(safeDouble(t['required_per_day'])),
            ),
            _kv(
              S.t(context, 'Proyeksi akhir bulan'),
              Fmt.rupiah(safeDouble(t['projected_eom'])),
            ),
            if ((t['eta_date']?.toString() ?? '').isNotEmpty)
              _kv(
                S.t(context, 'Estimasi capai BEP'),
                Fmt.date(t['eta_date']?.toString()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false, Color? color, bool small = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 9,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: small ? 12 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          Text(
            Fmt.rupiah(value),
            style: TextStyle(
              fontSize: small ? 12.5 : 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
