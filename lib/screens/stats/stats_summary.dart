import 'package:flutter/material.dart';

import '../../domain/entities/appointment.dart';
import '../../domain/services/stats_calculator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/formatters.dart';
import '../../widgets/dashboard/dashboard.dart';
import '../../widgets/smooth_scroll.dart';

/// Renders the cash report. All values come pre-calculated from
/// [PeriodStats]; this widget has no business logic.
class StatsSummary extends StatefulWidget {
  const StatsSummary({super.key, required this.stats, required this.onExport});

  final PeriodStats stats;
  final VoidCallback onExport;

  @override
  State<StatsSummary> createState() => _StatsSummaryState();
}

class _StatsSummaryState extends State<StatsSummary> {
  final _scrollCtrl = SmoothScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.stats;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final palette = dashboardPalette(theme.colorScheme);
    final success = dashboardSuccessColor(theme);
    String money(double value) => _money(value, locale);
    final manicurists = stats.byManicurist.values.toList()
      ..sort((a, b) => b.grossCents.compareTo(a.grossCents));
    final paidRatio = stats.gross <= 0
        ? 0.0
        : (stats.totalPayments / stats.gross).clamp(0.0, 1.0);

    return SingleChildScrollView(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DashboardKpiGrid(
                children: [
                  DashboardKpiCard(
                    icon: Icons.attach_money,
                    label: l10n.summaryTotalGross,
                    value: money(stats.gross),
                    emphasized: true,
                  ),
                  DashboardKpiCard(
                    icon: Icons.event_available_outlined,
                    label: l10n.summaryAppointments,
                    value: '${stats.appointmentCount}',
                  ),
                  DashboardKpiCard(
                    icon: Icons.receipt_long_outlined,
                    label: l10n.cashAverageTicket,
                    value: money(stats.averageTicket),
                  ),
                  DashboardKpiCard(
                    icon: Icons.check_circle_outline,
                    label: l10n.summaryTotalPaid,
                    value: money(stats.totalPayments),
                    accent: success,
                  ),
                  DashboardKpiCard(
                    icon: Icons.pending_actions_outlined,
                    label: l10n.summaryUnpaid,
                    value: money(stats.outstanding),
                    accent: theme.colorScheme.error,
                  ),
                  DashboardKpiCard(
                    icon: Icons.trending_up,
                    label: l10n.summaryBusinessProfit,
                    value: money(stats.businessProfit),
                    accent: success,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final summary = _summaryCard(
                    context,
                    stats,
                    l10n,
                    money,
                    palette,
                    success,
                    paidRatio,
                  );
                  final payments = _paymentsCard(
                    context,
                    stats,
                    l10n,
                    money,
                    palette,
                    theme,
                  );
                  if (constraints.maxWidth < 980) {
                    return Column(
                      children: [summary, const SizedBox(height: 10), payments],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: summary),
                      const SizedBox(width: 10),
                      Expanded(flex: 4, child: payments),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              _manicuristsCard(
                context,
                manicurists,
                l10n,
                money,
                palette,
                success,
                theme,
              ),
              const SizedBox(height: 10),
              _exportCard(context, l10n),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(
    BuildContext context,
    PeriodStats stats,
    AppLocalizations l10n,
    String Function(double) money,
    List<Color> palette,
    Color success,
    double paidRatio,
  ) {
    final theme = Theme.of(context);
    return DashboardCard(
      title: l10n.cashSummary,
      subtitle: l10n.cashDistribution,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final donut = DashboardDonutBlock(
            segments: [
              DashboardDonutSegment(
                label: l10n.summaryToPay,
                value: stats.manicuristPay,
                color: palette[1],
              ),
              DashboardDonutSegment(
                label: l10n.summaryBusinessProfit,
                value: stats.businessProfit,
                color: palette[2],
              ),
            ],
            centerLabel: l10n.summaryTotalGross,
            centerValue: money(stats.gross),
            formatValue: (value) => money(value.toDouble()),
            size: 160,
            emptyLabel: l10n.emptyCash,
          );
          final collection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.cashCollection,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      l10n.cashCollected,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    '${(paidRatio * 100).round()}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: paidRatio,
                  minHeight: 8,
                  color: success,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 12),
              _AmountTile(
                label: l10n.cashCollected,
                value: money(stats.totalPayments),
                color: success,
              ),
              const SizedBox(height: 6),
              _AmountTile(
                label: l10n.cashPending,
                value: money(stats.outstanding),
                color: stats.hasOutstanding
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          );
          if (constraints.maxWidth < 560) {
            return Column(
              children: [donut, const SizedBox(height: 14), collection],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: donut),
              const SizedBox(width: 16),
              Expanded(flex: 4, child: collection),
            ],
          );
        },
      ),
    );
  }

  Widget _paymentsCard(
    BuildContext context,
    PeriodStats stats,
    AppLocalizations l10n,
    String Function(double) money,
    List<Color> palette,
    ThemeData theme,
  ) {
    final total = stats.totalPayments;
    return DashboardCard(
      title: l10n.summaryPaymentMethods,
      child: Column(
        children: [
          for (var i = 0; i < PaymentEntry.allMethods.length; i++)
            _PaymentMethodRow(
              label: PaymentEntry.allMethods[i] == 'efectivo'
                  ? l10n.paymentCash
                  : PaymentEntry.displayNameFor(PaymentEntry.allMethods[i]),
              amount: stats.paymentsByMethod[PaymentEntry.allMethods[i]] ?? 0,
              share: total <= 0
                  ? 0
                  : (stats.paymentsByMethod[PaymentEntry.allMethods[i]] ?? 0) /
                        total,
              color: palette[i % palette.length],
              money: money,
              theme: theme,
            ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.summaryTotalPaid,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                money(total),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          if (stats.hasOutstanding) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.summaryUnpaid,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
                Text(
                  money(stats.outstanding),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _manicuristsCard(
    BuildContext context,
    List<ManicuristStats> manicurists,
    AppLocalizations l10n,
    String Function(double) money,
    List<Color> palette,
    Color success,
    ThemeData theme,
  ) {
    final maxGross = manicurists.fold<double>(
      0,
      (max, item) => item.gross > max ? item.gross : max,
    );
    return DashboardCard(
      title: l10n.cashManicuristDetail,
      trailing: Text(
        '${manicurists.length}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      child: manicurists.isEmpty
          ? Text(
              l10n.cashNoManicurists,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final columns = (constraints.maxWidth / 300).floor().clamp(
                  1,
                  4,
                );
                const spacing = 10.0;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (var i = 0; i < manicurists.length; i++)
                      SizedBox(
                        width: width,
                        child: _ManicuristTile(
                          stats: manicurists[i],
                          color: palette[i % palette.length],
                          share: maxGross <= 0
                              ? 0
                              : manicurists[i].gross / maxGross,
                          money: money,
                          success: success,
                          theme: theme,
                          l10n: l10n,
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }

  Widget _exportCard(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final description = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.summaryExportExcel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.cashExportDescription,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
            final button = FilledButton.icon(
              icon: const Icon(Icons.file_download_outlined, size: 18),
              label: Text(l10n.summaryExportExcel),
              onPressed: widget.onExport,
            );
            if (constraints.maxWidth < 620) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  description,
                  const SizedBox(height: 10),
                  Align(alignment: Alignment.centerRight, child: button),
                ],
              );
            }
            return Row(
              children: [
                Icon(
                  Icons.table_view_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(child: description),
                const SizedBox(width: 12),
                button,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AmountTile extends StatelessWidget {
  const _AmountTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({
    required this.label,
    required this.amount,
    required this.share,
    required this.color,
    required this.money,
    required this.theme,
  });

  final String label;
  final double amount;
  final double share;
  final Color color;
  final String Function(double) money;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 8, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 12)),
              ),
              Text(
                money(amount),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: share.clamp(0.0, 1.0),
              minHeight: 5,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManicuristTile extends StatelessWidget {
  const _ManicuristTile({
    required this.stats,
    required this.color,
    required this.share,
    required this.money,
    required this.success,
    required this.theme,
    required this.l10n,
  });

  final ManicuristStats stats;
  final Color color;
  final double share;
  final String Function(double) money;
  final Color success;
  final ThemeData theme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final initial = stats.name.trim().isEmpty
        ? '?'
        : stats.name.trim().characters.first.toUpperCase();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: color.withValues(alpha: 0.18),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${stats.count} · ${formatPrice(stats.percentage)}%',
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                money(stats.gross),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share.clamp(0.0, 1.0),
              minHeight: 6,
              color: color,
              backgroundColor: theme.colorScheme.surface,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.cashNet,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                money(stats.net),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _money(double value, String locale) {
  final raw = formatPrice(value);
  final negative = raw.startsWith('-');
  final unsigned = negative ? raw.substring(1) : raw;
  final parts = unsigned.split('.');
  final integer = locale.startsWith('en')
      ? parts[0].replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
        )
      : parts[0].replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
  final separator = locale.startsWith('en') ? '.' : ',';
  final body = parts.length == 1 ? integer : '$integer$separator${parts[1]}';
  return '${negative ? '-' : ''}\$$body';
}
