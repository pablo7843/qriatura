import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:qriatura/core/analysis.dart';
import 'package:qriatura/core/blocklist.dart';
import 'package:qriatura/core/game.dart';
import 'package:qriatura/core/history.dart';
import 'package:qriatura/core/qr_content.dart';
import 'package:qriatura/core/unshorten.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('risk', () {
    const cases = {
      'https://www.google.com/search?q=login': (RiskLevel.safe, null),
      'https://example.org/menu': (RiskLevel.safe, null),
      'HTTPS://EXAMPLE.ORG/MENU': (RiskLevel.safe, null),
      'www.example.org': (RiskLevel.safe, null),
      'https://correos.es': (RiskLevel.safe, null),
      'http://example.org': (RiskLevel.warning, Check.https),
      'https://bit.ly/3abc': (RiskLevel.warning, Check.shortener),
      'https://myt.co/3abc': (RiskLevel.safe, null), // not t.co
      'https://example.org/verify': (RiskLevel.warning, Check.keywords),
      'https://a.b.c.example.org': (RiskLevel.warning, Check.subdomains),
      'https://notgoogle.com/login': (RiskLevel.warning, Check.keywords),
      'https://192.168.1.10/a': (RiskLevel.dangerous, Check.ipAddress),
      'https://[2001:db8::1]/a': (RiskLevel.dangerous, Check.ipAddress),
      'https://example.org/app.apk?v=2': (RiskLevel.dangerous, Check.download),
      'https://prize.top': (RiskLevel.dangerous, Check.tld),
      'https://example.top.org': (RiskLevel.safe, null),
      'https://pаypal.com': (RiskLevel.dangerous, Check.lookalike), // Cyrillic "а"
      'https://xn--pypal-4ve.com': (RiskLevel.dangerous, Check.lookalike),
      'https://paypal.com@example.org': (RiskLevel.dangerous, Check.disguise),
      'Win a prize: http://192.168.1.10/a': (RiskLevel.dangerous, Check.ipAddress),
      'WIFI:T:nopass;S:Bar;;': (RiskLevel.warning, Check.openWifi),
      'WIFI:T:WPA;S:Bar;P:1234;;': (RiskLevel.safe, null),
      'tel:+34600000000': (RiskLevel.safe, null),
    };
    cases.forEach((raw, expected) {
      test(raw, () {
        final result = analyze(raw);
        expect(result.risk, expected.$1);
        if (expected.$2 != null) expect(result.findings.first.check, expected.$2);
      });
    });

    test('a listed website is dangerous even if nothing else looks wrong', () {
      for (final url in ['https://example.org', 'https://EXAMPLE.org./a', 'see www.example.org']) {
        expect(analyze(url, isListed: (h) => h == 'example.org').findings.first.check, Check.blocklist);
      }
    });
  });

  test('content is understood', () {
    final wifi = QrContent.parse(wifiCode(r'Bar; "La\Pla"', 'a:b;c'));
    expect((wifi.wifiName, wifi.wifiPassword), (r'Bar; "La\Pla"', 'a:b;c'));
    // The fields can come in any order
    expect(QrContent.parse('WIFI:S:TIPS;T:WPA;P:PS:1;;').wifiName, 'TIPS');
    expect(QrContent.parse('MAILTO:a@b.es').type, QrType.email);
    expect(QrContent.parse('smsto:600:hola').target?.scheme, 'sms');
    expect(QrContent.parse('BEGIN:VCARD\nN:Climent;Pablo\nFN:Pablo Climent\nEND:VCARD').title, 'Pablo Climent');
    expect(QrContent.parse('just text').target, null);
    expect(QrContent.parse('https://').uri, null);
    // Browsers read "\" as "/", so the website is the first one
    expect(QrContent.parse(r'https://example.org\@paypal.com').uri?.host, 'example.org');
  });

  test('codes made here are read back', () {
    final contact = QrContent.parse(contactCode('Ana; López, S.L.', '+34 600 00 00 00', 'ana@example.org'));
    expect((contact.type, contact.title), (QrType.contact, 'Ana; López, S.L.'));
    final email = QrContent.parse(emailCode('ana@example.org', '¿Quedamos?', 'A las 5 & sin prisa'));
    expect(email.target?.queryParameters, {'subject': '¿Quedamos?', 'body': 'A las 5 & sin prisa'});
    expect(emailCode('ana@example.org', '', ''), 'mailto:ana@example.org');
    expect(QrContent.parse(phoneCode('+34 600-00 00 00')).raw, 'tel:+34600000000');
    final place = analyze(placeCode('Plaza de la Reina, 1, València'));
    expect(place.verdict, RiskLevel.safe);
    expect(place.uri?.queryParameters['query'], 'Plaza de la Reina, 1, València');
    final wifi = QrContent.parse('WIFI:T:SAE;S:Bar;P:abc;H:true;;');
    expect((wifi.wifiType, wifi.isWifiHidden), ('SAE', true));
  });

  test('finds the links of a message', () {
    expect(linksIn('Mira (https://example.org/a), y www.example.com.'), ['https://example.org/a', 'www.example.com']);
    expect(linksIn('Tu paquete: correos-paquete.shop/pago!'), ['https://correos-paquete.shop/pago']);
    expect(linksIn('*bit.ly/abc*'), ['https://bit.ly/abc']);
    expect(linksIn('https://en.wikipedia.org/wiki/Mercury_(planet)'), ['https://en.wikipedia.org/wiki/Mercury_(planet)']);
    expect(linksIn('Hola.que tal, escribe a ana@example.org a las 10.30'), isEmpty);
    // The website is the end of the name
    expect(linksIn('google.com.evil.io/x'), ['https://google.com.evil.io/x']);
  });

  test('of several links, the most dangerous is checked', () {
    expect(pickFrom('https://example.org y https://192.0.2.1/x y http://example.com'), 'https://192.0.2.1/x');
    expect(pickFrom('ok.example.org/a bad.test/x', isListed: (h) => h == 'bad.test'), 'https://bad.test/x');
    expect(pickFrom('Mesa 12'), 'Mesa 12');
    final contact = contactCode('Ana', '', 'ana@example.org');
    expect(pickFrom(contact), contact);
  });

  group('unshorten', () {
    Future<String?> follow(String link, Map<String, String> steps, [List<Uri>? asked]) async =>
        (await unshorten(Uri.parse(link), ask: (uri) async {
          asked?.add(uri);
          return steps['$uri'];
        }))
            ?.toString();

    test('goes through several, always encrypted, and does not visit the end', () async {
      final asked = <Uri>[];
      final steps = {'https://bit.ly/a': 'https://is.gd/b', 'https://is.gd/b': 'http://evil.top/x'};
      expect(await follow('http://bit.ly/a', steps, asked), 'http://evil.top/x');
      expect(asked.map((u) => '$u'), ['https://bit.ly/a', 'https://is.gd/b']);
    });

    test('never takes a page of the shortener for the end', () async {
      expect(await follow('https://bit.ly/a', {}), null);
      expect(await follow('https://tinyurl.com/a', {'https://tinyurl.com/a': '/'}), null);
      expect(await follow('https://rb.gy/a', {'https://rb.gy/a': 'https://www.rb.gy/'}), null);
      expect(await follow('https://bit.ly/a', {'https://bit.ly/a': 'https://bit.ly/a'}), null);
      const warning = 'https://bitly.com/a/warning?hash=a&url=https%3A%2F%2Fevil.top%2Fx';
      expect(await follow('https://bit.ly/a', {'https://bit.ly/a': warning}), 'https://evil.top/x');
      expect(await follow('https://bit.ly/a', {'https://bit.ly/a': 'https://bitly.com/pages'}), null);
    });

    test('does not tell a spy that the link was opened', () async {
      expect(canUnshorten(Uri.parse('https://grabify.link/a')), false);
      expect(
        await follow('https://bit.ly/a', {'https://bit.ly/a': 'https://grabify.link/a'}),
        'https://grabify.link/a',
      );
    });
  });

  test('the game never has doubtful links, and mixes both kinds', () {
    final seen = <String>{};
    for (var seed = 0; seed < 200; seed++) {
      final links = dealGame(Random(seed));
      expect(links.length, gameLength);
      expect(links.map((l) => l.content.raw).toSet().length, gameLength);
      expect(links.where((l) => l.risk == RiskLevel.dangerous).length, inInclusiveRange(4, 6));
      for (final link in links) {
        seen.add(link.content.raw);
        expect(link.risk, isNot(RiskLevel.warning), reason: link.content.raw);
      }
    }
    expect(seen.length, 28);
  });

  group('blocklist', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('qr_shield'));
    tearDown(() => folder.deleteSync(recursive: true));

    final list = ['# Title', for (var i = 0; i < 100; i++) 'site$i.test', 'BAD.test'].join('\n');
    Blocklist create(Future<String> Function(Uri) download) => Blocklist(() async => folder, download: download);

    test('is downloaded once and kept', () async {
      var downloads = 0;
      Future<String> download(Uri _) async {
        downloads++;
        return list;
      }

      await create(download).load();
      final second = create(download);
      await second.load();
      expect(downloads, 2); // one for each source
      expect(second.size, 101);
      expect(second.contains('login.bad.test'), true);
      expect(second.contains('notbad.test'), false);
      expect(second.contains('test'), false);
    });

    test('survives a failed update', () async {
      await create((_) async => list).load();
      final blocklist = create((_) async => '<html>error</html>');
      await blocklist.load();
      await blocklist.update();
      expect(blocklist.hasFailed, true);
      expect(blocklist.contains('bad.test'), true);
    });
  });

  test('history keeps the newest first, without repeats, and what was known then', () async {
    SharedPreferences.setMockInitialValues({'history': ['broken']});
    final prefs = await SharedPreferences.getInstance();
    final history = History(prefs);
    for (var i = 0; i < 205; i++) {
      history.add(Scan('https://example.org/$i', DateTime(2026)));
    }
    history.add(Scan('https://example.org/50', DateTime(2027), listed: true));

    final saved = History(prefs).scans;
    expect(saved.length, 200);
    expect(saved.first.content, 'https://example.org/50');
    expect(saved.where((s) => s.content == 'https://example.org/50').length, 1);
    expect(saved.first.check(Blocklist(() async => Directory.systemTemp)).risk, RiskLevel.dangerous);
  });
}
