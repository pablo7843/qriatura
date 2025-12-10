import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // --- NUEVA FUNCIÓN DE MAPEO ---
  // Mapea el código de idioma a su nombre legible.
  String _getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'es':
        return 'Español';
      case 'en':
        return 'English';
    // Añade más casos si añades más idiomas a supportedLocales
      default:
        return languageCode.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    // Determinar si está en modo oscuro
    final isDarkMode = settingsProvider.themeMode == ThemeMode.dark;

    // Obtener el código de idioma actualmente seleccionado
    final currentLanguageCode = settingsProvider.locale?.languageCode;

    // Obtener la lista de pares (código, nombre)
    final languageOptions = SettingsProvider.supportedLocales.map((locale) {
      return {'code': locale.languageCode, 'name': _getLanguageName(locale.languageCode)};
    }).toList();


    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: ListView(
        children: [
          // --- 1. CAMBIAR TEMA (CLARO / OSCURO) ---
          SwitchListTile(
            title: const Text('Tema Oscuro'),
            subtitle: const Text('Activar o desactivar el modo oscuro'),
            secondary: const Icon(Icons.brightness_6),
            value: isDarkMode,
            onChanged: (bool value) {
              settingsProvider.toggleTheme(value);
            },
          ),
          const Divider(),

          // --- 2. CAMBIAR IDIOMA ---
          ListTile(
            title: const Text('Idioma'),
            // Muestra el nombre completo del idioma actual o 'Sistema'
            subtitle: Text(currentLanguageCode != null
                ? _getLanguageName(currentLanguageCode)
                : 'Sistema'
            ),
            trailing: DropdownButton<String?>(
              value: currentLanguageCode,
              items: [
                // Opción 1: Sistema (valor: null)
                const DropdownMenuItem(
                  value: null,
                  child: Text('Sistema'),
                ),

                // Opción 2: Idiomas Soportados (usando el nombre legible)
                ...languageOptions.map((option) {
                  return DropdownMenuItem(
                    value: option['code'], // El valor que se guarda y usa es el código ('es', 'en')
                    child: Text(option['name']!), // El texto visible es el nombre ('Español', 'English')
                  );
                }),
              ],
              onChanged: (String? newValue) {
                settingsProvider.setLocale(newValue);
              },
            ),
          ),
          const Divider(),

          // --- 3. CAMBIAR TAMAÑO DE FUENTE ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tamaño de Fuente',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Slider(
                  value: settingsProvider.fontSizeFactor,
                  min: 0.8,
                  max: 1.2,
                  divisions: 4,
                  label: '${(settingsProvider.fontSizeFactor * 100).round()}%',
                  onChanged: (double value) {
                    settingsProvider.setFontSize(value);
                  },
                ),
                Text(
                  'Este es un ejemplo del tamaño de texto actual.',
                  textScaler: TextScaler.linear(1.0),
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}