import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/scan_result_model.dart';
import '../../../service/history_service.dart';
import '../../../styles/styles.dart';

class HistoryDetailScreen extends StatelessWidget {
  final int scanId;
  const HistoryDetailScreen({super.key, required this.scanId});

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

  String _riskTitle(String risk, AppLocalizations l10n) {
    switch (risk.toLowerCase()) {
      case 'safe':      return l10n.histDetailSafe;
      case 'warning':   return l10n.histDetailWarning;
      case 'dangerous': return l10n.histDetailDanger;
      default:          return risk;
    }
  }

  bool _isOpenable(String content) =>
      content.startsWith('http://') ||
      content.startsWith('https://') ||
      content.startsWith('www.') ||
      content.startsWith('mailto:') ||
      content.startsWith('tel:') ||
      content.startsWith('sms:') ||
      content.startsWith('geo:');

  Future<void> _performLaunch(
      BuildContext context, String url, AppLocalizations l10n) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.cannotOpen(url)),
          backgroundColor: Styles.dangerColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
  }

  Future<void> _showDangerousAlert(
      BuildContext context, String url, AppLocalizations l10n) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Styles.dangerColor.withOpacity(0.1),
                  shape: BoxShape.circle),
              child:
                  Icon(Icons.gpp_bad_rounded, color: Styles.dangerColor, size: 24),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(l10n.highRiskTitle,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        content: Text(l10n.histDetailDangerWarning,
            style: const TextStyle(fontSize: 14, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Styles.dangerColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _performLaunch(context, url, l10n);
            },
            child: Text(l10n.openAtMyRisk),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(
      BuildContext context, String url, String risk, AppLocalizations l10n) async {
    String cleanUrl = url;
    if (!cleanUrl.contains('://')) cleanUrl = 'https://$url';
    if (risk.toLowerCase() == 'dangerous') {
      await _showDangerousAlert(context, cleanUrl, l10n);
    } else {
      await _performLaunch(context, cleanUrl, l10n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.histDetailTitle)),
      body: FutureBuilder<ScanResultModel?>(
        future: HistoryService().getScanById(scanId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data == null) {
            return Center(
              child: Text(
                snapshot.hasError
                    ? l10n.errorWithMessage(snapshot.error.toString())
                    : l10n.histDetailNotFound(scanId),
                style: TextStyle(color: Colors.grey.shade500),
              ),
            );
          }

          final item = snapshot.data!;
          final color = _riskColor(item.riskLevel);
          final formattedDate =
              DateFormat('dd/MM/yyyy · HH:mm:ss').format(item.createdAt.toLocal());
          final openable = _isOpenable(item.content);

          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.85), color],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 1.5),
                        ),
                        child: Icon(_riskIcon(item.riskLevel),
                            size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _riskTitle(item.riskLevel, l10n),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID #${item.id} · $formattedDate',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.8), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(context, color, [
                        _infoRow(Icons.category_rounded, l10n.histDetailType,
                            item.contentType, color),
                        const Divider(height: 1),
                        _infoRow(Icons.access_time_rounded,
                            l10n.histDetailDateTime, formattedDate, color),
                        const Divider(height: 1),
                        _infoRow(Icons.fingerprint_rounded, l10n.histDetailId,
                            '#${item.id}', color),
                      ]),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.histDetailContent.toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              color: Colors.grey.shade500,
                              letterSpacing: 1.2,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.copy_rounded,
                                size: 18, color: color),
                            tooltip: l10n.copy,
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: item.content));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(children: [
                                    const Icon(Icons.check_circle,
                                        color: Colors.white, size: 18),
                                    const SizedBox(width: 8),
                                    Text(l10n.copiedToClipboard),
                                  ]),
                                  backgroundColor: Styles.safeColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  margin: const EdgeInsets.all(16),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: color.withOpacity(0.2)),
                        ),
                        child: SelectableText(
                          item.content,
                          style: const TextStyle(
                              fontSize: 14, height: 1.5, fontFamily: 'monospace'),
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (openable)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _launchUrl(
                                context, item.content, item.riskLevel, l10n),
                            icon: const Icon(Icons.open_in_new_rounded),
                            label: Text(l10n.openContent),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: color,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context, Color accent, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
        ),
      ),
      child: Column(children: rows),
    );
  }

  Widget _infoRow(
      IconData icon, String title, String value, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: accentColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
