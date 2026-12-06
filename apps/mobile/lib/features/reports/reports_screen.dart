import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../domain/summaries.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.semaine;

  @override
  Widget build(BuildContext context) {
    final ops = ref.watch(operationsProvider).valueOrNull ?? const [];
    final report = buildReport(ops, _period, DateTime.now());
    final net = report.totals.net;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KHeader(title: 'Rapports', showBack: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              children: [
                // Période
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: KColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: KColors.ligne),
                  ),
                  child: Row(
                    children: [
                      for (final p in ReportPeriod.values)
                        Expanded(
                          child: Semantics(
                            selected: p == _period,
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => setState(() => _period = p),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: p == _period ? KColors.baobab : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  p.label,
                                  style: KText.sans(14, weight: 700, color: p == _period ? KColors.surBaobab : KColors.encre),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Solde de la période
                KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entrées moins sorties ${_period.suffix}',
                        style: KText.sans(14, weight: 600, color: KColors.encreDouce),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            net >= 0 ? Icons.south_west_rounded : Icons.north_east_rounded,
                            color: net >= 0 ? KColors.entree : KColors.sortie,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: FittedBox(
                              child: Text(
                                formatSigned(net.abs(), isEntry: net >= 0),
                                style: KText.montantXl.copyWith(color: net >= 0 ? KColors.entree : KColors.sortie),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Entrées ${formatFcfa(report.totals.entrees)} · Sorties ${formatFcfa(report.totals.sorties)}',
                        style: KText.sans(13, color: KColors.encreDouce, tabular: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 7 derniers jours
                KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('7 derniers jours', style: KText.sans(15, weight: 700, color: KColors.encre)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _Legend(color: KColors.entree, label: '↙ Entrées'),
                          const SizedBox(width: 14),
                          _Legend(color: KColors.sortie, label: '↗ Sorties'),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _WeekChart(bars: report.lastSevenDays),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Où part l'argent
                KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Où part l'argent", style: KText.sans(15, weight: 700, color: KColors.encre)),
                      const SizedBox(height: 10),
                      if (report.topExpenses.isEmpty)
                        Text('Aucune dépense sur la période.', style: KText.sans(14, color: KColors.encreDouce))
                      else
                        for (final c in report.topExpenses) ...[
                          Row(
                            children: [
                              Expanded(child: Text(c.label, style: KText.sans(14, weight: 600, color: KColors.encre))),
                              Text(formatFcfa(c.amount), style: KText.sans(14, weight: 700, color: KColors.encre, tabular: true)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: c.ratio,
                              minHeight: 8,
                              color: KColors.sortie,
                              backgroundColor: KColors.sortieClair,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                KButton(
                  label: 'Envoyer au comptable (Excel, PDF)',
                  icon: Icons.outgoing_mail,
                  onPressed: () => showKSnack(context, 'Export comptable : prochain lot (le format est prévu côté API)'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ce solde compare les entrées et les sorties d\'argent. Le résultat '
                  'comptable (SYSCOHADA) est calculé à partir du grand livre.',
                  style: KText.sans(12, color: KColors.encreDouce, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 6),
          Text(label, style: KText.sans(12, weight: 600, color: KColors.encreDouce)),
        ],
      );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.bars});

  final List<DayBar> bars;

  static const _maxHeight = 110.0;

  @override
  Widget build(BuildContext context) {
    var max = 1;
    for (final b in bars) {
      if (b.totals.entrees > max) max = b.totals.entrees;
      if (b.totals.sorties > max) max = b.totals.sorties;
    }
    double h(int v) => v == 0 ? 2 : (v / max * _maxHeight).clamp(4, _maxHeight).toDouble();

    return SizedBox(
      height: _maxHeight + 24,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final b in bars)
            Expanded(
              child: Semantics(
                label: '${formatDayLabel(b.day, DateTime.now())} : '
                    'entrées ${formatFcfa(b.totals.entrees)}, sorties ${formatFcfa(b.totals.sorties)}',
                excludeSemantics: true,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          width: 10,
                          height: h(b.totals.entrees),
                          decoration: BoxDecoration(color: KColors.entree, borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(width: 3),
                        Container(
                          width: 10,
                          height: h(b.totals.sorties),
                          decoration: BoxDecoration(color: KColors.sortie, borderRadius: BorderRadius.circular(3)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(weekdayInitial(b.day), style: KText.sans(12, weight: 600, color: KColors.encreDouce)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
