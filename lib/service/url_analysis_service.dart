import '../features/shield/domain/risk_level.dart';

/// Detailed forensic result of a URL analysis.
class UrlAnalysisDetail {
  final RiskLevel risk;
  final bool hasScheme;
  final String scheme;
  final String host;
  final String tld;
  final int urlLength;
  final int subdomainCount;
  final bool isHttps;
  final bool isIpAddress;
  final bool hasHomoglyphs;
  final bool isDangerousTld;
  final bool isShortener;
  final bool hasDangerousExtension;
  final String? dangerousExtension;
  final bool hasPhishingKeywords;
  final List<String> detectedKeywords;
  final bool hasExcessiveSubdomains;
  final bool isExcessiveLength;
  final bool isTrustedDomain;

  const UrlAnalysisDetail({
    required this.risk,
    required this.hasScheme,
    required this.scheme,
    required this.host,
    required this.tld,
    required this.urlLength,
    required this.subdomainCount,
    required this.isHttps,
    required this.isIpAddress,
    required this.hasHomoglyphs,
    required this.isDangerousTld,
    required this.isShortener,
    required this.hasDangerousExtension,
    this.dangerousExtension,
    required this.hasPhishingKeywords,
    required this.detectedKeywords,
    required this.hasExcessiveSubdomains,
    required this.isExcessiveLength,
    required this.isTrustedDomain,
  });
}

class UrlAnalysisService {
  static const _trustedDomains = [
    'google.com', 'microsoft.com', 'apple.com', 'amazon.com',
    'facebook.com', 'instagram.com', 'twitter.com', 'x.com',
    'linkedin.com', 'github.com', 'youtube.com', 'netflix.com',
    'spotify.com', 'paypal.com', 'stripe.com', 'cloudflare.com',
    'dropbox.com', 'adobe.com', 'samsung.com', 'huawei.com',
  ];

  static const _shorteners = [
    'bit.ly', 't.co', 'tinyurl.com', 'goo.gl', 'ow.ly', 'is.gd',
    'buff.ly', 'rebrand.ly', 'grabify.link', 'cutt.ly', 'short.io', 'rb.gy',
  ];

  static const _dangerousTlds = [
    '.xyz', '.click', '.top', '.tk', '.ml', '.ga', '.cf', '.gq', '.pw', '.zip',
  ];

  static const _dangerousExtensions = [
    '.exe', '.msi', '.apk', '.bat', '.scr', '.cmd', '.vbs', '.ps1',
  ];

  static const _phishingKeywords = [
    'login', 'verify', 'secure', 'account', 'password', 'update',
    'confirm', 'banking', 'signin', 'security-alert', 'wallet',
    'recovery', 'authenticate', 'credential',
  ];

  static bool isTrustedDomain(String host) =>
      _trustedDomains.any((d) => host == d || host.endsWith('.$d'));

  /// Full forensic analysis of a URL string.
  static UrlAnalysisDetail analyze(String value) {
    // "www.algo.com" llega sin esquema y también hay que analizarlo
    final uri = Uri.tryParse(
        value.toLowerCase().startsWith('www.') ? 'https://$value' : value);

    if (uri == null || !uri.hasScheme) {
      return const UrlAnalysisDetail(
        risk: RiskLevel.safe,
        hasScheme: false,
        scheme: '',
        host: '',
        tld: '',
        urlLength: 0,
        subdomainCount: 0,
        isHttps: false,
        isIpAddress: false,
        hasHomoglyphs: false,
        isDangerousTld: false,
        isShortener: false,
        hasDangerousExtension: false,
        hasPhishingKeywords: false,
        detectedKeywords: [],
        hasExcessiveSubdomains: false,
        isExcessiveLength: false,
        isTrustedDomain: false,
      );
    }

    final url  = value.toLowerCase();
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();

    final parts          = host.split('.');
    final tld            = parts.length >= 2 ? '.${parts.last}' : '';
    final subdomainCount = parts.length - 2;

    final isIpAddress = RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$').hasMatch(host);
    // Uri.host devuelve los caracteres no ASCII como %XX; "xn--" es su forma punycode
    final hasHomoglyphs = host.contains('%') ||
        host.contains('xn--') ||
        host.runes.any((r) => r > 127);
    final isDangerousTld = _dangerousTlds.any((t) => host.endsWith(t));
    final isShortener = _shorteners.any((s) => host == s);
    final isHttps = uri.scheme == 'https';
    final isExcessiveLength = value.length > 120;
    final hasExcessiveSubdomains = subdomainCount > 2;
    final isTrusted = isTrustedDomain(host);

    String? dangerousExtension;
    for (final ext in _dangerousExtensions) {
      if (path.endsWith(ext)) {
        dangerousExtension = ext;
        break;
      }
    }

    final detectedKeywords = isTrusted
        ? <String>[]
        : _phishingKeywords.where((k) => url.contains(k)).toList();

    // Determine risk
    RiskLevel risk = RiskLevel.safe;

    if (dangerousExtension != null ||
        isIpAddress ||
        hasHomoglyphs ||
        isDangerousTld) {
      risk = RiskLevel.dangerous;
    } else if (isShortener ||
        !isHttps ||
        isExcessiveLength ||
        detectedKeywords.isNotEmpty ||
        hasExcessiveSubdomains) {
      risk = RiskLevel.warning;
    }

    return UrlAnalysisDetail(
      risk: risk,
      hasScheme: true,
      scheme: uri.scheme,
      host: host,
      tld: tld,
      urlLength: value.length,
      subdomainCount: subdomainCount < 0 ? 0 : subdomainCount,
      isHttps: isHttps,
      isIpAddress: isIpAddress,
      hasHomoglyphs: hasHomoglyphs,
      isDangerousTld: isDangerousTld,
      isShortener: isShortener,
      hasDangerousExtension: dangerousExtension != null,
      dangerousExtension: dangerousExtension,
      hasPhishingKeywords: detectedKeywords.isNotEmpty,
      detectedKeywords: detectedKeywords,
      hasExcessiveSubdomains: hasExcessiveSubdomains,
      isExcessiveLength: isExcessiveLength,
      isTrustedDomain: isTrusted,
    );
  }

  /// Convenience: just the risk level.
  static RiskLevel getRiskLevel(String value) => analyze(value).risk;
}
