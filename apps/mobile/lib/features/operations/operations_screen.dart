import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../domain/models.dart';
import '../../domain/summaries.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';

enum _Filter {
  tout('Tout'),
  entrees('Entrées'),
  sorties('Sorties'),
  enAttente('À confirmer');

  const _Filter(this.label);
  final String label;
}

/// Ligne de la liste : en-tête de jour ou opération.
sealed class _Row {}

class _DayHeader extends _Row {
  _DayHeader(this.label, this.totals);
  final String label;
  final Totals totals;
}

class _OpRow extends _Row {
  _OpRow(this.op, {required this.last});
  final Operation op;
  final bool last;
}

class OperationsScreen extends ConsumerStatefulWidget {
  const OperationsScreen({super.key});

  @override
  ConsumerState<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends ConsumerState<OperationsScreen> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.tout;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Operation op) {
    final keep = switch (_filter) {
      _Filter.tout => true,
      _Filter.entrees => op.kind.isEntree,
      _Filter.sorties => !op.kind.isEntree,
      _Filter.enAttente => op.status != OperationStatus.confirmee || !op.synced,
    };
    if (!keep) return false;
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final digits = q.replaceAll(RegExp(r'\s'), '');
    return op.title.toLowerCase().contains(q) ||
        (op.counterparty?.toLowerCase().contains(q) ?? false) ||
        op.method.label.toLowerCase().contains(q) ||
        (digits.isNotEmpty && op.amount.toString().contains(digits));
  }

  List<_Row> _buildRows(List<Operation> ops, DateTime now) {
    final rows = <_Row>[];
    final filtered = ops.where(_matches).toList();
    for (var i = 0; i < filtered.length; i++) {
      final op = filtered[i];
      final isNewDay = i == 0 || !isSameDay(filtered[i - 1].createdAt, op.createdAt);
      if (isNewDay) {
        rows.add(_DayHeader(formatDayLabel(op.createdAt, now), totalsForDay(ops, op.createdAt)));
      }
      final isLastOfDay = i == filtered.length - 1 || !isSameDay(filtered[i + 1].createdAt, op.createdAt);
      rows.add(_OpRow(op, last: isLastOfDay));
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final opsAsync = ref.watch(operationsProvider);
    final reversed = ref.watch(reversedIdsProvider);
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;
    final pending = ref.watch(pendingSyncCountProvider);
    final rows = _buildRows(opsAsync.valueOrNull ?? const [], DateTime.now());

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KHeader(title: 'Opérations', showBack: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher une opération',
                prefixIcon: const Icon(Icons.search_rounded, color: KColors.encreDouce),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Effacer la recherche',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() {
                          _search.clear();
                          _query = '';
                        }),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              children: [
                for (final f in _Filter.values) ...[
                  KPill(label: f.label, selected: _filter == f, onTap: () => setState(() => _filter = f)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          if (!online || pending > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: OfflineBanner(online: online, pending: pending),
            ),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: Text(
                      opsAsync.isLoading ? 'Chargement…' : 'Aucune opération ne correspond.',
                      style: KText.sans(14, color: KColors.encreDouce),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: rows.length,
                    itemBuilder: (_, i) => switch (rows[i]) {
                      _DayHeader(:final label, :final totals) => Padding(
                          padding: EdgeInsets.only(top: i == 0 ? 4 : 18, bottom: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(label, style: KText.sans(13, weight: 700, color: KColors.encreDouce)),
                                ),
                              ),
                              Text(
                                formatSigned(totals.net.abs(), isEntry: totals.net >= 0),
                                style: KText.sans(13, weight: 700, color: KColors.encreDouce, tabular: true),
                              ),
                            ],
                          ),
                        ),
                      _OpRow(:final op, :final last) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: KColors.surface,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(_isFirstOfDay(rows, i) ? 14 : 0),
                              bottom: Radius.circular(last ? 14 : 0),
                            ),
                          ),
                          child: OperationTile(
                            operation: op,
                            reversed: reversed.contains(op.id),
                            divider: !last,
                            showStatusText: true,
                            onTap: () => context.push(Routes.operation(op.id)),
                          ),
                        ),
                    },
                  ),
          ),
        ],
      ),
    );
  }

  bool _isFirstOfDay(List<_Row> rows, int i) => i > 0 && rows[i - 1] is _DayHeader;
}
