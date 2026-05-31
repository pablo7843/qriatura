import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- CLASE DE AYUDA PARA LAS OPCIONES DE IDIOMA ---
class LanguageOption {
  final String code;
  final String name;
  final String flagCode;
  final Locale locale;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.flagCode,
    required this.locale,
  });
}

// --- CLASE PRINCIPAL DEL PROVEEDOR ---
class SettingsProvider with ChangeNotifier {

  // I. CONFIGURACIÓN DE DATOS ESTÁTICOS Y LOCALES SOPORTADOS
  static const List<LanguageOption> supportedLanguageOptions = [
    // El código de bandera 'ES' es para el español
    LanguageOption(code: 'es', name: 'Español', flagCode: 'ES', locale: Locale('es')),
    // El código de bandera 'US' es la convención para el inglés genérico
    LanguageOption(code: 'en', name: 'English', flagCode: 'US', locale: Locale('en')),
  ];

  static List<Locale> get supportedLocales => supportedLanguageOptions.map((e) => e.locale).toList();

  // II. ESTADO INTERNO Y PERSISTENCIA
  ThemeMode _themeMode = ThemeMode.system;
  double _fontSizeFactor = 1.0;
  Locale _locale = const Locale('es');
  Locale? _pendingLocale;
  bool _initialized = false;

  static const String _themeKey = 'themeMode';
  static const String _localeKey = 'languageCode';
  static const String _fontKey = 'fontSizeFactor';

  // III. GETTERS
  ThemeMode get themeMode => _themeMode;
  double get fontSizeFactor => _fontSizeFactor;
  Locale get locale => _locale;
  Locale? get pendingLocale => _pendingLocale;
  bool get initialized => _initialized;


  // IV. LÓGICA DE CARGA/GUARDADO

  Future<void> loadSettings() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Cargar Tema
      final themeIndex = prefs.getInt(_themeKey);
      if (themeIndex != null && themeIndex >= 0 && themeIndex < ThemeMode.values.length) {
        _themeMode = ThemeMode.values[themeIndex];
      }

      // Cargar Factor de Fuente
      _fontSizeFactor = prefs.getDouble(_fontKey) ?? 1.0;

      // Cargar Idioma
      final langCode = prefs.getString(_localeKey);
      if (langCode != null) {
        _locale = supportedLocales.firstWhere(
              (l) => l.languageCode == langCode,
          orElse: () => const Locale('es'),
        );
      }

    } catch (e) {
      // Si Shared Preferences falla, simplemente usamos los valores por defecto.
      debugPrint('❌ [SETTINGS_PROVIDER] Error al cargar la configuración: $e');
    }

    _initialized = true; // 🌟 ESTO ASEGURA QUE LA PANTALLA NO SE BLOQUEE 🌟
    notifyListeners();
  }

  Future<void> _saveSetting<T>(String key, T value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  // V. MÉTODOS DE MANEJO DE ESTADO

  void setThemeMode(ThemeMode newMode) {
    if (_themeMode != newMode) {
      _themeMode = newMode;
      _saveSetting<int>(_themeKey, newMode.index);
      notifyListeners();
    }
  }

  void setFontSizeFactor(double newFactor) {
    if (_fontSizeFactor != newFactor) {
      _fontSizeFactor = newFactor;
      _saveSetting<double>(_fontKey, newFactor);
      notifyListeners();
    }
  }

  // Idioma
  void setPendingLocale(Locale newLocale) {
    if (_pendingLocale != newLocale) {
      _pendingLocale = newLocale;
      notifyListeners();
    }
  }

  void discardPendingLocale() {
    _pendingLocale = null;
    notifyListeners();
  }

  void savePendingLocale() {
    if (_pendingLocale != null && _pendingLocale != _locale) {
      _locale = _pendingLocale!;
      _pendingLocale = null;
      _saveSetting<String>(_localeKey, _locale.languageCode);
      notifyListeners();
    } else {
      _pendingLocale = null;
      notifyListeners();
    }
  }
}