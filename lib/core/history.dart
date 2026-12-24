import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analysis.dart';
import 'blocklist.dart';
import 'qr_content.dart';

class Scan {
  final String content;
  final DateTime date;

  /// Whether the website was in the list of dangerous ones when it was scanned. Those websites
  /// do not last long, and the list forgets them.
  final bool listed;

  const Scan(this.content, this.date, {this.listed = false});

  factory Scan.now(String content, Blocklist list) =>
      Scan(content, DateTime.now(), listed: list.contains(QrContent.parse(content).uri?.host ?? ''));

  Analysis check(Blocklist list) =>
      analyze(content, isListed: listed || list.size > 0 ? (host) => listed || list.contains(host) : null);

  String toJson() => jsonEncode([content, date.millisecondsSinceEpoch, listed]);

  static Scan? fromJson(String text) {
    try {
      final [content as String, date as int, listed as bool] = jsonDecode(text) as List;
      return Scan(content, DateTime.fromMillisecondsSinceEpoch(date), listed: listed);
    } catch (e) {
      debugPrint('History: $e');
      return null;
    }
  }
}

/// Past scans, newest first. They only live on this phone.
class History with ChangeNotifier {
  History(this._prefs) : scans = [...?_prefs.getStringList(_key)?.map(Scan.fromJson).nonNulls];

  static const _key = 'history';
  static const _limit = 200;

  final SharedPreferences _prefs;
  final List<Scan> scans;

  void add(Scan scan) {
    scans.removeWhere((s) => s.content == scan.content);
    scans.insert(0, scan);
    if (scans.length > _limit) scans.removeLast();
    _save();
  }

  void restore(int index, Scan scan) {
    scans.insert(index, scan);
    _save();
  }

  void remove(Scan scan) {
    scans.remove(scan);
    _save();
  }

  void clear() {
    scans.clear();
    _save();
  }

  void _save() {
    _prefs.setStringList(_key, [for (final s in scans) s.toJson()]);
    notifyListeners();
  }
}
