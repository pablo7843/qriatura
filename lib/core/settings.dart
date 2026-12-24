import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings with ChangeNotifier {
  Settings(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode get theme => ThemeMode.values.asMap()[_prefs.getInt('themeMode')] ?? ThemeMode.system;

  /// Null follows the language of the phone.
  Locale? get locale => switch (_prefs.getString('languageCode')) { final code? => Locale(code), _ => null };

  set theme(ThemeMode value) {
    _prefs.setInt('themeMode', value.index);
    notifyListeners();
  }

  set locale(Locale? value) {
    value == null ? _prefs.remove('languageCode') : _prefs.setString('languageCode', value.languageCode);
    notifyListeners();
  }

  /// Most links guessed in a game, or null before the first one.
  int? get record => _prefs.getInt('record');

  set record(int? value) {
    if (value == null || value <= (record ?? -1)) return;
    _prefs.setInt('record', value);
    notifyListeners();
  }
}
