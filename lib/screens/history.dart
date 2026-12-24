import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/analysis.dart';
import '../core/blocklist.dart';
import '../core/history.dart';
import '../ui/common.dart';
import '../ui/creature.dart';
import '../ui/theme.dart';
import 'result.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  RiskLevel? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = context.watch<History>();
    final blocklist = context.watch<Blocklist>();
    if (history.scans.isEmpty) return EmptyState(l10n.historyEmpty, body: l10n.historyEmptyBody);

    final all = [for (final scan in history.scans) (scan, scan.check(blocklist))];
    final shown = [
      for (final item in all)
        if (_filter == null || item.$2.verdict == _filter) item,
    ];
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(
            spacing: 8,
            children: [
              for (final risk in RiskLevel.values.reversed)
                FilterChip(
                  selectedColor: riskColor(risk),
                  label: Text('${l10n.historyFilter(risk.name)} ${all.where((i) => i.$2.verdict == risk).length}'),
                  selected: _filter == risk,
                  onSelected: (isOn) => setState(() => _filter = isOn ? risk : null),
                ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? EmptyState(l10n.historyFilterEmpty)
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 11, 16),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220 * textScale.clamp(1, 1.6),
                    mainAxisExtent: 152 + 52 * textScale,
                    crossAxisSpacing: 7,
                    mainAxisSpacing: 7,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (_, i) => _Tile(shown[i].$1, shown[i].$2),
                ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.scan, this.analysis);

  final Scan scan;
  final Analysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final risk = analysis.verdict;
    return Sticker(
      color: riskColor(risk),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ResultScreen(scan))),
        child: Stack(
          alignment: Alignment.topCenter,
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                children: [
                  CreatureView(scan.content, risk, size: 120),
                  const Spacer(),
                  Text(
                    analysis.content.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${l10n.typeName(analysis.content.type.name)} · ${DateFormat.MMMd(locale).format(scan.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: ink, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (risk != null)
              Positioned(
                top: 9,
                right: 9,
                child: Icon(riskIcon(risk), color: ink, size: 24, semanticLabel: l10n.verdict(risk.name)),
              ),
          ],
        ),
      ),
    );
  }
}

class ClearHistoryButton extends StatelessWidget {
  const ClearHistoryButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = context.watch<History>();
    if (history.scans.isEmpty) return const SizedBox();
    return IconButton(
      tooltip: l10n.historyClear,
      icon: const Icon(Icons.delete_sweep_sharp),
      onPressed: () async {
        if (await context.confirm(l10n.historyClear, l10n.historyClearBody, l10n.clear)) history.clear();
      },
    );
  }
}
