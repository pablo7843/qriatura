import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Dangerous websites, kept on the phone so that no scanned address ever leaves it.
class Blocklist with ChangeNotifier {
  Blocklist(this._folder, {Future<String> Function(Uri)? download}) : _download = download ?? _get;

  static final _sources = [
    // Phishing: OpenPhish, IPThreat and PhishTank
    Uri.parse('https://malware-filter.gitlab.io/malware-filter/phishing-filter-domains.txt'),
    // Malware: URLhaus
    Uri.parse('https://malware-filter.gitlab.io/malware-filter/urlhaus-filter-domains-online.txt'),
  ];

  /// The lists are published twice a day.
  static const _maxAge = Duration(hours: 12);

  final Future<Directory> Function() _folder;
  final Future<String> Function(Uri) _download;

  Set<String> _hosts = {};
  DateTime? updated;
  bool isUpdating = false;
  bool hasFailed = false;

  int get size => _hosts.length;

  /// True if [host], or any domain it hangs from, is listed.
  bool contains(String host) {
    if (_hosts.contains(host)) return true;
    final dot = host.indexOf('.');
    return dot != -1 && contains(host.substring(dot + 1));
  }

  Future<File> get _file async => File('${(await _folder()).path}/blocklist.txt');

  Future<void> load() async {
    try {
      final file = await _file;
      if (await file.exists()) {
        _hosts = _parse(await file.readAsString());
        updated = await file.lastModified();
        notifyListeners();
      }
    } on IOException catch (e) {
      debugPrint('Blocklist: $e');
    }
    await refresh();
  }

  /// Updates the list if it is old.
  Future<void> refresh() async {
    if (updated == null || DateTime.now().difference(updated!) > _maxAge) await update();
  }

  Future<void> update() async {
    if (isUpdating) return;
    isUpdating = true;
    hasFailed = false;
    notifyListeners();
    try {
      final lists = (await Future.wait(_sources.map(_download))).map(_parse).toList();
      // An error page or a cut download must not replace a good list
      if (lists.any((l) => l.length < 100)) throw const FormatException('List too short');
      final hosts = lists.expand((l) => l).toSet();
      await (await _file).writeAsString(hosts.join('\n'), flush: true);
      _hosts = hosts;
      updated = DateTime.now();
    } on Exception catch (e) {
      debugPrint('Blocklist: $e');
      hasFailed = true;
    }
    isUpdating = false;
    notifyListeners();
  }

  static final _host = RegExp(r'^[a-z0-9_-]+(\.[a-z0-9_-]+)+$');

  static Set<String> _parse(String text) =>
      const LineSplitter().convert(text).map((l) => l.trim().toLowerCase()).where(_host.hasMatch).toSet();

  static Future<String> _get(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final response = await (await client.getUrl(uri)).close().timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}', uri: uri);
      return await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 60));
    } finally {
      client.close(force: true);
    }
  }
}
