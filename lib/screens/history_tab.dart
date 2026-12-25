import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/history_cubit.dart';
import '../bloc/settings_cubit.dart';
import '../models/check_record.dart';
import '../models/verdict.dart';
import '../utils/app_theme.dart';
import '../utils/context_ext.dart';
import '../widgets/async_list.dart';
import '../widgets/status_view.dart';
import 'product_screen.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = context.watch<SettingsCubit>();
    final onlyDanger = settings.state.onlyDanger;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabHistory),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Text(l.onlyDanger),
              labelStyle: TextStyle(
                color: onlyDanger
                    ? Theme.of(context).colorScheme.onPrimary
                    : null,
              ),
              selected: onlyDanger,
              onSelected: settings.setOnlyDanger,
            ),
          ),
        ],
      ),
      body: AsyncList<HistoryCubit, CheckRecord>(
        builder: (context, all) {
          final items = onlyDanger
              ? [
                  for (final r in all)
                    if (r.level == VerdictLevel.danger) r,
                ]
              : all;
          if (items.isEmpty) {
            return StatusView(
              icon: Icons.receipt_long_outlined,
              title: all.isEmpty ? l.historyEmpty : l.historyNoDanger,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: items.length + 1,
            itemBuilder: (context, i) =>
                i == 0 ? _Summary(all) : _RecordCard(items[i - 1]),
          );
        },
      ),
    );
  }
}

/// Полоса из результатов: сколько продуктов каждого цвета.
class _Summary extends StatelessWidget {
  const _Summary(this.records);

  final List<CheckRecord> records;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final counts = {
      for (final level in VerdictLevel.values)
        level: records.where((r) => r.level == level).length,
    }..removeWhere((_, n) => n == 0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.checkedCount(records.length),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                for (final MapEntry(:key, :value) in counts.entries)
                  Expanded(
                    flex: value,
                    child: Container(height: 18, color: key.color),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final MapEntry(:key, :value) in counts.entries)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(key.icon, color: key.color, size: 18),
                    const SizedBox(width: 4),
                    Text('${l.verdictTitle(key.name)}: $value'),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard(this.record);

  final CheckRecord record;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final date = DateFormat.MMMd(l.localeName).add_Hm().format(record.checkedAt);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 14, right: 4),
        leading: Icon(record.level.icon, color: record.level.color, size: 32),
        title: Text(
          record.productName.isEmpty ? l.unnamedProduct : record.productName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${l.verdictTitle(record.level.name)} · $date'),
        trailing: IconButton(
          tooltip: l.delete,
          icon: const Icon(Icons.close),
          onPressed: () => context.read<HistoryCubit>().delete(record),
        ),
        onTap: () => openProduct(context, record.barcode),
      ),
    );
  }
}
