enum QrType { url, wifi, email, phone, sms, geo, contact, text }

/// What a code says, once understood.
class QrContent {
  final String raw;
  final QrType type;

  /// The first website mentioned, even inside a message or a contact.
  final Uri? uri;

  final String wifiName;
  final String wifiPassword;

  const QrContent._(this.raw, this.type, {this.uri, this.wifiName = '', this.wifiPassword = ''});

  /// Kind of protection of the network: WPA, SAE, WEP…
  String get wifiType => _wifi(raw, 'T');
  bool get isWifiHidden => _wifi(raw, 'H').toLowerCase() == 'true';

  factory QrContent.parse(String text) {
    final raw = text.trim();
    // Many codes carry the address in capitals, because it takes less space
    final lower = raw.toLowerCase();
    bool starts(String prefix) => lower.startsWith(prefix);

    if (starts('wifi:')) {
      return QrContent._(raw, QrType.wifi, wifiName: _wifi(raw, 'S'), wifiPassword: _wifi(raw, 'P'));
    }
    final type = switch (lower) {
      _ when starts('http://') || starts('https://') || starts('www.') => QrType.url,
      _ when starts('mailto:') => QrType.email,
      _ when starts('tel:') => QrType.phone,
      _ when starts('sms:') || starts('smsto:') => QrType.sms,
      _ when starts('geo:') => QrType.geo,
      _ when starts('begin:vcard') || starts('mecard:') => QrType.contact,
      _ => QrType.text,
    };
    final link = type == QrType.url ? raw : _link.firstMatch(raw)?[0];
    return QrContent._(raw, type, uri: link == null ? null : _parse(link));
  }

  /// What a person would call it in a list.
  String get title => switch (type) {
        QrType.url => uri?.host ?? raw,
        QrType.wifi => wifiName,
        QrType.contact => _unescape(RegExp(r'(?:^|\n)FN[^:]*:(.+)').firstMatch(raw)?[1]?.trim() ?? raw),
        QrType.text => raw,
        _ => raw.substring(raw.indexOf(':') + 1),
      };

  /// Address to hand over to the phone, or null if there is nothing to open.
  Uri? get target => switch (type) {
        QrType.url => uri,
        QrType.sms => Uri.tryParse(raw.replaceFirst(RegExp('^smsto:', caseSensitive: false), 'sms:')),
        QrType.email || QrType.phone || QrType.geo => Uri.tryParse(raw),
        _ => uri,
      };
}

final _link = RegExp(r'(https?://|www\.)[^\s<>"]+', caseSensitive: false);

Uri? _parse(String link) {
  final uri = Uri.tryParse(link.toLowerCase().startsWith('www.') ? 'https://$link' : link);
  if (uri == null || uri.host.isEmpty) return null;
  // "evil.com." is the same website as "evil.com", but would not be found in the list
  return uri.host.endsWith('.') ? uri.replace(host: uri.host.substring(0, uri.host.length - 1)) : uri;
}

/// Reads a field of WIFI:T:WPA;S:name;P:password;; where \ escapes the special characters.
String _wifi(String raw, String key) {
  final value = RegExp('(?:^WIFI:|;)$key:((?:\\\\.|[^;\\\\])*)', caseSensitive: false).firstMatch(raw)?[1] ?? '';
  return _unescape(value);
}

String _unescape(String s) => s.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!);

/// The opposite of reading it: text for a code that connects to a network.
String wifiCode(String name, String password) {
  String escape(String s) => s.replaceAllMapped(RegExp(r'[\\;,":]'), (m) => '\\${m[0]}');
  return 'WIFI:T:${password.isEmpty ? 'nopass' : 'WPA'};S:${escape(name)};P:${escape(password)};;';
}

/// Text for a code that adds a contact, as a vCard.
String contactCode(String name, String phone, String email) {
  String escape(String s) => s.replaceAllMapped(RegExp(r'[\\;,]'), (m) => '\\${m[0]}');
  return [
    'BEGIN:VCARD',
    'VERSION:3.0',
    'N:;${escape(name)};;;',
    'FN:${escape(name)}',
    if (phone.isNotEmpty) 'TEL:${escape(phone)}',
    if (email.isNotEmpty) 'EMAIL:${escape(email)}',
    'END:VCARD',
  ].join('\n');
}

/// Text for a code that starts an email.
String emailCode(String address, String subject, String message) {
  final extras = [
    if (subject.isNotEmpty) 'subject=${Uri.encodeComponent(subject)}',
    if (message.isNotEmpty) 'body=${Uri.encodeComponent(message)}',
  ];
  return 'mailto:$address${extras.isEmpty ? '' : '?${extras.join('&')}'}';
}

/// Text for a code that calls a number.
String phoneCode(String number) => 'tel:${number.replaceAll(RegExp(r'[^\d+]'), '')}';

/// Text for a code that shows a place. A link and not "geo:", which iPhones do not understand.
String placeCode(String place) =>
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeQueryComponent(place)}';

/// Endings with which a name in the middle of a sentence is taken for a website.
// ponytail: with other endings it needs a "/" behind, to tell "evil.io" from "Hello.how are you"
const _endings = 'com|es|net|org|info|biz|io|app|dev|shop|online|site|store|live|me|co|eu|cat|gal|eus|fr|pt|it|de|'
    'uk|mx|ar|xyz|click|top|tk|ml|ga|cf|gq|pw|zip';

final _links = RegExp(
  r'(?:https?://|www\.)[^\s<>"]+|(?<![@\w.\-/])(?:[a-z0-9-]+\.)+'
  '(?:(?:$_endings)(?![\\w-]|\\.\\w)(?:/[^\\s<>"]*)?|[a-z]{2,}/[^\\s<>"]+)',
  caseSensitive: false,
);

/// All the links in a message, even those written without https.
List<String> linksIn(String text) => [
      for (final match in _links.allMatches(text))
        // What closes the sentence is not part of the link, unless it was opened inside
        if (match[0]!.replaceFirst(RegExp(match[0]!.contains('(') ? r'[.,;:!?]+$' : r'[.,;:!?)\]}»”*_]+$'), '')
            case final link)
          RegExp('^(https?://|www\\.)', caseSensitive: false).hasMatch(link) ? link : 'https://$link',
    ];
