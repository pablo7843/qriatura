import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/scan_result_model.dart';
import '../../../service/history_service.dart';
import '../../../styles/styles.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<ScanResultModel>> _historyFuture;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _historyFuture = HistoryService().getHistory();
  }

  void _refresh() => setState(() => _historyFuture = HistoryService().getHistory());

  Color _riskColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'safe':      return Styles.safeColor;
      case 'warning':   return Styles.warningColor;
      case 'dangerous': return Styles.dangerColor;
      default:          return Colors.grey;
    }
  }

  IconData _riskIcon(String risk) {
    switch (risk.toLowerCase()) {
      case 'safe':      return Icons.verified_rounded;
      case 'warning':   return Icons.warning_amber_rounded;
      case 'dangerous': return Icons.gpp_bad_rounded;
      default:          return Icons.help_outline_rounded;
    }
  }

  String _riskLabel(String risk, AppLocalizations l10n) {
    switch (risk.toLowerCase()) {
      case 'safe':      return l10n.historyRiskSafe;
      case 'warning':   return l10n.historyRiskWarning;
      case 'dangerous': return l10n.historyRiskDanger;
      default:          return risk;
    }
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}  '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (Supabase.instance.client.auth.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.historyTitle)),
        body: Center(child: Text(l10n.historyLoginRequired)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(l10n),
          Expanded(
            child: FutureBuilder<List<ScanResultModel>>(
              future: _historyFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 48, color: Styles.dangerColor),
                        const SizedBox(height: 12),
                        Text(l10n.historyLoadError,
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 15)),
                      ],
                    ),
                  );
                }

                final all = snapshot.data ?? [];
                final items = _filter == 'all'
                    ? all
                    : all.where((i) => i.riskLevel.toLowerCase() == _filter).toList();

                if (items.isEmpty) return _buildEmpty(l10n, all.isEmpty);

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildCard(items[index], context, l10n),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(AppLocalizations l10n) {
    final filters = [
      ('all',       l10n.historyFilterAll,     Colors.blueAccent),
      ('safe',      l10n.historyFilterSafe,    Styles.safeColor),
      ('warning',   l10n.historyFilterWarning, Styles.warningColor),
      ('dangerous', l10n.historyFilterDanger,  Styles.dangerColor),
    ];

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: filters.map((f) {
          final isSelected = _filter == f.$1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? f.$3.withOpacity(0.15) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? f.$3 : Colors.grey.withOpacity(0.3),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    f.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? f.$3 : Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCard(ScanResultModel item, BuildContext context, AppLocalizations l10n) {
    final color = _riskColor(item.riskLevel);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => context.goNamed('history_detail',
            pathParameters: {'id': item.id.toString()}),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: color.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(_riskIcon(item.riskLevel), color: color, size: 20),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(top: 12, bottom: 12, right: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _badge(_riskLabel(item.riskLevel, l10n), color),
                            const SizedBox(width: 8),
                            _badge(item.contentType, Colors.grey),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(item.createdAt),
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(Icons.chevron_right_rounded,
                      color: Colors.grey.shade400, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n, bool neverScanned) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              neverScanned
                  ? Icons.qr_code_rounded
                  : Icons.filter_list_off_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              neverScanned
                  ? l10n.historyEmptyTitle
                  : l10n.historyFilterEmptyTitle,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              neverScanned
                  ? l10n.historyEmptyBody
                  : l10n.historyFilterEmptyBody,
              style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade400,
                  height: 1.4),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
