import 'qr_content.dart';

enum RiskLevel { safe, warning, dangerous }

/// Everything the app looks at. Each one either raises a flag or passes.
enum Check {
  blocklist,
  disguise,
  lookalike,
  ipAddress,
  download,
  tld,
  https,
  shortener,
  keywords,
  subdomains,
  length,
  openWifi,
}

class Finding {
  final Check check;
  final RiskLevel level;

  /// The piece of the address that raised the flag, if there is one worth showing.
  final String detail;

  const Finding(this.check, [this.level = RiskLevel.safe, this.detail = '']);
}

class Analysis {
  final QrContent content;

  /// The website behind the code, or null if it does not lead to any.
  final Uri? uri;

  /// Worst first.
  final List<Finding> findings;

  const Analysis(this.content, this.uri, this.findings);

  /// Null when there is nothing to judge: a text or a phone number is neither good nor bad.
  RiskLevel? get verdict => findings.isEmpty ? null : risk;

  RiskLevel get risk => findings.isEmpty ? RiskLevel.safe : findings.first.level;
}

const _trusted = [
  'google.com', 'microsoft.com', 'apple.com', 'amazon.com', 'facebook.com', 'instagram.com', //
  'twitter.com', 'x.com', 'linkedin.com', 'github.com', 'youtube.com', 'netflix.com',
  'spotify.com', 'paypal.com', 'stripe.com', 'cloudflare.com', 'dropbox.com', 'adobe.com',
  'samsung.com', 'huawei.com',
];

const shorteners = [
  'bit.ly', 't.co', 'tinyurl.com', 'goo.gl', 'ow.ly', 'is.gd', 'buff.ly', 'rebrand.ly', //
  'grabify.link', 'cutt.ly', 'short.io', 'rb.gy',
];

const _riskyTlds = ['xyz', 'click', 'top', 'tk', 'ml', 'ga', 'cf', 'gq', 'pw', 'zip'];

const _riskyFiles = ['.exe', '.msi', '.apk', '.bat', '.scr', '.cmd', '.vbs', '.ps1'];

const _phishingWords = [
  'login', 'verify', 'secure', 'account', 'password', 'update', 'confirm', 'banking', //
  'signin', 'security-alert', 'wallet', 'recovery', 'authenticate', 'credential',
];

final _ip = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');

/// Decides how much a code can be trusted. [isListed] tells whether a host is in the list of
/// dangerous websites.
Analysis analyze(String raw, {bool Function(String host)? isListed}) {
  final content = QrContent.parse(raw);
  final uri = content.uri;
  if (uri == null) {
    return Analysis(content, null, [
      if (content.type == QrType.wifi && content.wifiPassword.isEmpty)
        const Finding(Check.openWifi, RiskLevel.warning),
    ]);
  }

  final host = uri.host.toLowerCase();
  final url = uri.toString().toLowerCase();
  final path = uri.path.toLowerCase();
  final labels = host.split('.');
  final isIp = _ip.hasMatch(host) || host.contains(':');
  final isTrusted = _trusted.any((d) => host == d || host.endsWith('.$d'));
  final file = _riskyFiles.where(path.endsWith).firstOrNull;
  final words = isTrusted ? const <String>[] : _phishingWords.where(url.contains).toList();

  Finding flag(Check check, bool isBad, RiskLevel level, [String detail = '']) =>
      isBad ? Finding(check, level, detail) : Finding(check);

  final findings = [
    if (isListed != null) flag(Check.blocklist, isListed(host), RiskLevel.dangerous),
    // https://bank.com@evil.com leads to evil.com
    flag(Check.disguise, uri.userInfo.isNotEmpty, RiskLevel.dangerous, '${uri.userInfo}@'),
    // Uri.host turns non-ASCII characters into %XX, and "xn--" is their punycode form
    flag(Check.lookalike, host.contains('%') || host.contains('xn--'), RiskLevel.dangerous),
    flag(Check.ipAddress, isIp, RiskLevel.dangerous, host),
    flag(Check.download, file != null, RiskLevel.dangerous, file ?? ''),
    flag(Check.tld, _riskyTlds.contains(labels.last), RiskLevel.dangerous, '.${labels.last}'),
    flag(Check.https, uri.scheme != 'https', RiskLevel.warning),
    flag(Check.shortener, shorteners.contains(host), RiskLevel.warning, host),
    flag(Check.keywords, words.isNotEmpty, RiskLevel.warning, words.join(', ')),
    flag(Check.subdomains, !isIp && labels.length > 4, RiskLevel.warning),
    flag(Check.length, raw.length > 120, RiskLevel.warning),
  ];
  return Analysis(content, uri, [
    for (final level in RiskLevel.values.reversed) ...findings.where((f) => f.level == level),
  ]);
}

/// What to check of a text shared by another app: its most dangerous link, or all of it if there
/// are no links.
String pickFrom(String text, {bool Function(String host)? isListed}) {
  final type = QrContent.parse(text).type;
  final links = type == QrType.text || type == QrType.url ? linksIn(text) : const <String>[];
  if (links.isEmpty) return text;
  int risk(String link) => analyze(link, isListed: isListed).risk.index;
  return links.reduce((a, b) => risk(b) > risk(a) ? b : a);
}
