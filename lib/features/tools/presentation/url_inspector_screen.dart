import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../service/url_analysis_service.dart';
import '../../../features/shield/domain/risk_level.dart';
import '../../../styles/styles.dart';

class UrlInspectorScreen extends StatefulWidget {
  const UrlInspectorScreen({super.key});

  @override
  State<UrlInspectorScreen> createState() => _UrlInspectorScreenState();
}

class _UrlInspectorScreenState extends State<UrlInspectorScreen> {
  final _urlCtrl  = TextEditingController();
  final _formKey  = GlobalKey<FormState>();
  UrlAnalysisDetail? _result;
  String? _cloudResult;
  bool _cloudLoading = false;

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  void _analyze() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _result = UrlAnalysisService.analyze(_urlCtrl.text.trim());
      _cloudResult = null;
    });
  }

  Future<void> _cloudCheck(AppLocalizations l10n) async {
    if (_result == null) return;
    setState(() => _cloudLoading = true);
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'check-qr',
        body: {'url': _urlCtrl.text.trim()},
      );
      final status = response.data['status'] ?? 'safe';
      final threat = response.data['threat_type'] ?? 'none';
      setState(() {
        _cloudResult = status == 'malicious'
            ? l10n.urlInspectorCloudMalicious(threat)
            : l10n.urlInspectorCloudClean;
      });
    } catch (_) {
      setState(() => _cloudResult = AppLocalizations.of(context)!.urlInspectorCloudOffline);
    } finally {
      setState(() => _cloudLoading = false);
    }
  }

  Color _riskColor(RiskLevel r) {
    switch (r) {
      case RiskLevel.safe:      return Styles.safeColor;
      case RiskLevel.warning:   return Styles.warningColor;
      case RiskLevel.dangerous: return Styles.dangerColor;
    }
  }

  String _riskLabel(RiskLevel r, AppLocalizations l10n) {
    switch (r) {
      case RiskLevel.safe:      return l10n.urlInspectorResultSafe;
      case RiskLevel.warning:   return l10n.urlInspectorResultWarning;
      case RiskLevel.dangerous: return l10n.urlInspectorResultDanger;
    }
  }

  IconData _riskIcon(RiskLevel r) {
    switch (r) {
      case RiskLevel.safe:      return Icons.verified_rounded;
      case RiskLevel.warning:   return Icons.warning_amber_rounded;
      case RiskLevel.dangerous: return Icons.gpp_bad_rounded;
    }
  }

  String _riskDesc(RiskLevel r, AppLocalizations l10n) {
    switch (r) {
      case RiskLevel.safe:      return l10n.urlInspectorSafeDesc;
      case RiskLevel.warning:   return l10n.urlInspectorWarningDesc;
      case RiskLevel.dangerous: return l10n.urlInspectorDangerDesc;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.urlInspectorTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _urlCtrl,
                    keyboardType: TextInputType.url,
                    decoration: Styles.fieldDecoration(
                      context, l10n.urlInspectorInputLabel, Icons.link_rounded,
                    ).copyWith(hintText: l10n.urlInspectorHint),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.urlInspectorValidate
                        : null,
                    onFieldSubmitted: (_) => _analyze(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _analyze,
                      icon: const Icon(Icons.manage_search_rounded),
                      label: Text(l10n.urlInspectorButton),
                      style: Styles.elevatedButton(Styles.primaryColor),
                    ),
                  ),
                ],
              ),
            ),

            if (_result != null) ...[
              const SizedBox(height: 28),
              _buildRiskBanner(_result!, l10n),
              const SizedBox(height: 20),

              _sectionLabel(l10n.urlInspectorSectionDomain),
              const SizedBox(height: 8),
              _buildInfoCard(context, [
                _row(Icons.lock_rounded, l10n.urlInspectorProtocol,
                    _result!.scheme.toUpperCase(),
                    ok: _result!.isHttps),
                _row(Icons.dns_rounded, l10n.urlInspectorHost,
                    _result!.host.isEmpty ? l10n.noData : _result!.host),
                _row(Icons.public_rounded, l10n.urlInspectorTld,
                    _result!.tld.isEmpty ? l10n.noData : _result!.tld,
                    ok: !_result!.isDangerousTld),
                _row(Icons.account_tree_rounded, l10n.urlInspectorSubdomains,
                    l10n.urlInspectorLevels(_result!.subdomainCount),
                    ok: !_result!.hasExcessiveSubdomains),
                _row(Icons.straighten_rounded, l10n.urlInspectorUrlLength,
                    l10n.urlInspectorChars(_result!.urlLength),
                    ok: !_result!.isExcessiveLength),
              ]),

              const SizedBox(height: 16),
              _sectionLabel(l10n.urlInspectorSectionThreats),
              const SizedBox(height: 8),
              _buildInfoCard(context, [
                _row(Icons.router_rounded, l10n.urlInspectorIpDirect,
                    _result!.isIpAddress
                        ? l10n.urlInspectorDetected
                        : l10n.urlInspectorNotDetected,
                    ok: !_result!.isIpAddress),
                _row(Icons.font_download_rounded, l10n.urlInspectorHomoglyph,
                    _result!.hasHomoglyphs
                        ? l10n.urlInspectorDetected
                        : l10n.urlInspectorNotDetected,
                    ok: !_result!.hasHomoglyphs),
                _row(Icons.link_off_rounded, l10n.urlInspectorShortener,
                    _result!.isShortener
                        ? l10n.urlInspectorHiddenDest
                        : l10n.no,
                    ok: !_result!.isShortener),
                _row(Icons.file_download_rounded, l10n.urlInspectorDangerExt,
                    _result!.hasDangerousExtension
                        ? (_result!.dangerousExtension ?? l10n.urlInspectorDetected)
                        : l10n.none,
                    ok: !_result!.hasDangerousExtension),
                _row(Icons.phishing_rounded, l10n.urlInspectorPhishingKw,
                    _result!.hasPhishingKeywords
                        ? _result!.detectedKeywords.join(', ')
                        : l10n.none,
                    ok: !_result!.hasPhishingKeywords),
                _row(Icons.verified_rounded, l10n.urlInspectorTrustedDomain,
                    _result!.isTrustedDomain
                        ? l10n.urlInspectorWhitelist
                        : l10n.no,
                    ok: _result!.isTrustedDomain),
              ]),

              const SizedBox(height: 20),
              _sectionLabel(l10n.urlInspectorSectionCloud),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).dividerTheme.color ??
                        Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_cloudResult != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _cloudResult!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _cloudResult!.startsWith('⛔')
                                ? Styles.dangerColor
                                : _cloudResult!.startsWith('⚠️')
                                    ? Styles.warningColor
                                    : Styles.safeColor,
                            height: 1.4,
                          ),
                        ),
                      ),
                    Text(l10n.urlInspectorCloudDesc,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                            height: 1.4)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _cloudLoading ? null : () => _cloudCheck(l10n),
                        icon: _cloudLoading
                            ? const SizedBox(
                                width: 16, height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.cloud_sync_rounded, size: 18),
                        label: Text(_cloudLoading
                            ? l10n.urlInspectorChecking
                            : l10n.urlInspectorCloudButton),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Styles.primaryColor,
                          side: const BorderSide(color: Styles.primaryColor),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRiskBanner(UrlAnalysisDetail detail, AppLocalizations l10n) {
    final color = _riskColor(detail.risk);
    final label = _riskLabel(detail.risk, l10n);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(_riskIcon(detail.risk), color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.urlInspectorResultPrefix(label),
                    style: TextStyle(
                        color: color, fontSize: 17, fontWeight: FontWeight.w800)),
                Text(_riskDesc(detail.risk, l10n),
                    style:
                        TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title) => Text(
    title.toUpperCase(),
    style: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w800,
        color: Colors.grey.shade500, letterSpacing: 1.2),
  );

  Widget _buildInfoCard(BuildContext context, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value, {bool? ok}) {
    Color badgeColor = ok == null
        ? Colors.grey
        : ok
            ? Styles.safeColor
            : Styles.dangerColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade500),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          if (ok != null)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                ok ? Icons.check_rounded : Icons.close_rounded,
                size: 14, color: badgeColor,
              ),
            ),
        ],
      ),
    );
  }
}
