import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ⬅️ Necesario

class SettingsProvider extends ChangeNotifier {
  // Claves para Shared Preferences
  static const _themeKey = 'app_theme_mode';
  static const _fontFactorKey = 'app_font_factor';
  static const _localeKey = 'app_locale';

  // --- Propiedades con valores por defecto ---
  ThemeMode _themeMode = ThemeMode.system;
  double _fontSizeFactor = 1.0;
  Locale? _locale;

  ThemeMode get themeMode => _themeMode;
  double get fontSizeFactor => _fontSizeFactor;
  Locale? get locale => _locale;

  static const List<Locale> supportedLocales = [
    Locale('es', 'ES'),
    Locale('en', 'US'),
  ];

  // Constructor: Inicia la carga de preferencias
  SettingsProvider() {
    _loadPreferences();
  }

  // --- 1. FUNCIÓN DE CARGA ---
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Cargar Tema
    final themeIndex = prefs.getInt(_themeKey);
    if (themeIndex != null && themeIndex >= 0 && themeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIndex];
    } else {
      _themeMode = ThemeMode.system;
    }

    // Cargar Factor de Fuente
    _fontSizeFactor = prefs.getDouble(_fontFactorKey) ?? 1.0;

    // Cargar Idioma
    final langCode = prefs.getString(_localeKey);
    if (langCode != null) {
      _locale = Locale(langCode);
    } else {
      _locale = null;
    }

    // Notificar a los listeners una vez que se han cargado los valores
    notifyListeners();
  }

  // --- 2. MÉTODOS DE ACTUALIZACIÓN Y GUARDADO ---

  void toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    // Guardar la preferencia
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, _themeMode.index);
  }

  void setFontSize(double factor) async {
    _fontSizeFactor = factor;
    notifyListeners();

    // Guardar la preferencia
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontFactorKey, _fontSizeFactor);
  }

  void setLocale(String? languageCode) async {
    if (languageCode == null) {
      _locale = null;
      // Si es nulo (sistema), borramos la clave
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_localeKey);
    } else {
      _locale = Locale(languageCode);
      // Guardar la preferencia
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, languageCode);
    }
    notifyListeners();
  }
}