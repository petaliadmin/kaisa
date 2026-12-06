import '../core/dates.dart';
import 'models.dart';

class Totals {
  const Totals({required this.entrees, required this.sorties});
  final int entrees;
  final int sorties;
  int get net => entrees - sorties;

  static const zero = Totals(entrees: 0, sorties: 0);
}

/// Totaux des opérations comptées dans le solde, entre [from] (inclus) et
/// [to] (exclu).
Totals totalsBetween(Iterable<Operation> ops, DateTime from, DateTime to) {
  var entrees = 0;
  var sorties = 0;
  for (final op in ops) {
    if (!op.countsInBalance) continue;
    if (op.createdAt.isBefore(from) || !op.createdAt.isBefore(to)) continue;
    if (op.kind.isEntree) {
      entrees += op.amount;
    } else {
      sorties += op.amount;
    }
  }
  return Totals(entrees: entrees, sorties: sorties);
}

Totals totalsForDay(Iterable<Operation> ops, DateTime day) {
  final start = startOfDay(day);
  return totalsBetween(ops, start, start.add(const Duration(days: 1)));
}

enum ReportPeriod {
  jour('Jour', 'du jour', 1),
  semaine('Semaine', 'de la semaine', 7),
  mois('Mois', 'du mois', 30);

  const ReportPeriod(this.label, this.suffix, this.days);
  final String label;
  final String suffix;
  final int days;
}

class DayBar {
  const DayBar({required this.day, required this.totals});
  final DateTime day;
  final Totals totals;
}

class CategoryShare {
  const CategoryShare({
    required this.label,
    required this.amount,
    required this.ratio,
  });
  final String label;
  final int amount;

  /// Part relative à la plus grosse catégorie (0..1), pour la barre.
  final double ratio;
}

class PeriodReport {
  const PeriodReport({
    required this.period,
    required this.totals,
    required this.lastSevenDays,
    required this.topExpenses,
  });

  final ReportPeriod period;
  final Totals totals;
  final List<DayBar> lastSevenDays;
  final List<CategoryShare> topExpenses;
}

PeriodReport buildReport(
  List<Operation> ops,
  ReportPeriod period,
  DateTime now,
) {
  final end = startOfDay(now).add(const Duration(days: 1));
  final start = end.subtract(Duration(days: period.days));
  final totals = totalsBetween(ops, start, end);

  final bars = <DayBar>[
    for (var i = 6; i >= 0; i--)
      DayBar(
        day: startOfDay(now).subtract(Duration(days: i)),
        totals: totalsForDay(ops, now.subtract(Duration(days: i))),
      ),
  ];

  final byCategory = <String, int>{};
  for (final op in ops) {
    if (op.kind.isEntree || !op.countsInBalance || op.isReversal) continue;
    if (op.createdAt.isBefore(start) || !op.createdAt.isBefore(end)) continue;
    final label = op.category?.label ?? 'Autre';
    byCategory[label] = (byCategory[label] ?? 0) + op.amount;
  }
  final sorted = byCategory.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final max = sorted.isEmpty ? 1 : sorted.first.value;
  final top = [
    for (final e in sorted.take(4))
      CategoryShare(label: e.key, amount: e.value, ratio: e.value / max),
  ];

  return PeriodReport(
    period: period,
    totals: totals,
    lastSevenDays: bars,
    topExpenses: top,
  );
}
