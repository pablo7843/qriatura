import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../../styles/styles.dart';
import '../../../utils/qr_type_detector.dart';
import '../../shield/domain/risk_level.dart';

class ResultScreen extends StatefulWidget {
  final String result;
  final RiskLevel risk;
  final String threat;
  final QRContentType qrType;

  const ResultScreen({
    super.key,
    required this.result,
    required this.risk,
    this.threat = 'none',
    this.qrType = QRContentType.text,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _riskColor {
    switch (widget.risk) {
      case RiskLevel.safe:      return Styles.safeColor;
      case RiskLevel.warning:   return Styles.warningColor;
      case RiskLevel.dangerous: return Styles.dangerColor;
    }
  }

  List<Color> get _gradientColors {
    switch (widget.risk) {
      case RiskLevel.safe:      return [const Color(0xFF005B35), const Color(0xFF00C853)];
      case RiskLevel.warning:   return [const Color(0xFF7B3300), const Color(0xFFFF6D00)];
      case RiskLevel.dangerous: return [const Color(0xFF5D0000), const Color(0xFFD50000)];
    }
  }

  IconData get _riskIcon {
    switch (widget.risk) {
      case RiskLevel.safe:      return Icons.verified_rounded;
      case RiskLevel.warning:   return Icons.warning_amber_rounded;
      case RiskLevel.dangerous: return Icons.gpp_bad_rounded;
    }
  }

  String _riskTitle(AppLocalizations l10n) {
    switch (widget.risk) {
      case RiskLevel.safe:      return l10n.resultSafeTitle;
      case RiskLevel.warning:   return l10n.resultWarningTitle;
      case RiskLevel.dangerous: return l10n.resultDangerTitle;
    }
  }

  String _riskSubtitle(AppLocalizations l10n) {
    switch (widget.risk) {
      case RiskLevel.safe:      return l10n.resultSafeSubtitle;
      case RiskLevel.warning:   return l10n.resultWarningSubtitle;
      case RiskLevel.dangerous: return l10n.resultDangerSubtitle;
    }
  }

  bool get _showThreatBadge =>
      widget.threat != 'none' && widget.threat.isNotEmpty && widget.threat != 'Offline Scan';

  void _copyToClipboard(AppLocalizations l10n) {
    Clipboard.setData(ClipboardData(text: widget.result));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Text(l10n.copiedToClipboard),
      ]),
      backgroundColor: Styles.safeColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _performLaunch(BuildContext context, String url, AppLocalizations l10n) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.cannotOpen(url)),
          backgroundColor: Styles.dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
  }

  Future<void> _showDangerousAlert(BuildContext context, String url, AppLocalizations l10n) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Styles.dangerColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.gpp_bad_rounded, color: Styles.dangerColor, size: 26),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(l10n.highRiskTitle,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(TextSpan(
              text: '${l10n.resultDangerClassified} ',
              style: const TextStyle(fontSize: 15, height: 1.5),
              children: [
                TextSpan(
                  text: l10n.resultDangerWord,
                  style: TextStyle(fontWeight: FontWeight.w800, color: Styles.dangerColor),
                ),
                const TextSpan(text: '.'),
              ],
            )),
            const SizedBox(height: 10),
            Text(l10n.resultDangerExposure,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            ...[l10n.resultDangerReason1, l10n.resultDangerReason2, l10n.resultDangerReason3]
                .map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(children: [
                        Icon(Icons.circle, size: 6, color: Styles.dangerColor),
                        const SizedBox(width: 8),
                        Text(r, style: const TextStyle(fontSize: 14)),
                      ]),
                    )),
            const SizedBox(height: 16),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Styles.dangerColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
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

  Future<void> _launchContent(BuildContext context, AppLocalizations l10n) async {
    String url = widget.result;
    if (!url.contains('://') && widget.qrType == QRContentType.url) {
      url = 'https://$url';
    }
    if (widget.risk == RiskLevel.dangerous) {
      await _showDangerousAlert(context, url, l10n);
    } else {
      await _performLaunch(context, url, l10n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        context.canPop() ? context.pop() : context.goNamed('scan');
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(l10n.resultScreenTitle,
              style: const TextStyle(color: Colors.white, fontSize: 17)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () =>
                context.canPop() ? context.pop() : context.goNamed('scan'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.copy_rounded, color: Colors.white),
              tooltip: l10n.copy,
              onPressed: () => _copyToClipboard(l10n),
            ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: FadeTransition(
                opacity: _fade,
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    ScaleTransition(
                      scale: _scale,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                        child: Icon(_riskIcon, size: 64, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _riskTitle(l10n),
                      style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w900,
                        color: Colors.white, letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        _riskSubtitle(l10n),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8), height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.13),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.25), width: 1.5),
                              ),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _chip(
                                        icon: QRTypeDetector.iconFor(widget.qrType),
                                        label: QRTypeDetector.labelFor(widget.qrType),
                                      ),
                                      if (_showThreatBadge) ...[
                                        const SizedBox(width: 8),
                                        _chip(
                                          icon: Icons.bug_report,
                                          label: widget.threat,
                                          isRed: true,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    l10n.resultDetectedContent,
                                    style: const TextStyle(
                                        color: Colors.white60, fontSize: 11,
                                        fontWeight: FontWeight.w600, letterSpacing: 0.8),
                                  ),
                                  const SizedBox(height: 6),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: SelectableText(
                                        widget.result,
                                        style: const TextStyle(
                                          color: Colors.white, fontSize: 14,
                                          height: 1.5, fontFamily: 'monospace',
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        children: [
                          if (QRTypeDetector.isOpenable(widget.qrType))
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _launchContent(context, l10n),
                                icon: const Icon(Icons.open_in_new_rounded),
                                label: Text(l10n.openContent),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: _riskColor,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  textStyle: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 15),
                                ),
                              ),
                            ),
                          if (QRTypeDetector.isOpenable(widget.qrType))
                            const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => context.goNamed('scan'),
                              icon: const Icon(Icons.qr_code_scanner_rounded),
                              label: Text(l10n.resultScanAnother),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white54, width: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                textStyle: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip({required IconData icon, required String label, bool isRed = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isRed
            ? Colors.red.shade900.withOpacity(0.5)
            : Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isRed ? Colors.red.shade300 : Colors.white38, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
