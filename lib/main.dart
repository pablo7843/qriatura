import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart'; // ⬅️ Necesario
import 'package:flutter_localizations/flutter_localizations.dart'; // ⬅️ Necesario

import 'app/app_router.dart';
import 'providers/settings_provider.dart'; // ⬅️ Necesario

const supabaseUrl = 'https://posjjceqvyixaqixhuoh.supabase.co';
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBvc2pqY2VxdnlpeGFxaXhodW9oIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUyODUxMDMsImV4cCI6MjA4MDg2MTEwM30.dvVYTFrViET7jJCM4SxqL2nOLEvL1QQIUQ-FS90z0f0';

// Define el color primario una sola vez
const Color _primaryColor = Color(0xFF3D5AFE);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- INICIALIZACIÓN DE SUPABASE ---
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  // ---------------------------------

  // ⬅️ Envolvemos la app con el proveedor de ajustes (SettingsProvider)
  runApp(
    ChangeNotifierProvider(
      create: (_) => SettingsProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Función para crear el tema basado en el brillo
  ThemeData _buildTheme(Brightness brightness, double textScaleFactor) {
    // Usamos MaterialColor.fromARGB para crear una PrimarySwatch a partir del color primario
    final MaterialColor primarySwatch = MaterialColor(
      _primaryColor.value,
      <int, Color>{
        50: _primaryColor.withOpacity(0.1),
        100: _primaryColor.withOpacity(0.2),
        200: _primaryColor.withOpacity(0.3),
        300: _primaryColor.withOpacity(0.4),
        400: _primaryColor.withOpacity(0.6),
        500: _primaryColor, // El color original es el 500
        600: _primaryColor.withOpacity(0.8),
        700: _primaryColor.withOpacity(0.9),
        800: _primaryColor,
        900: _primaryColor,
      },
    );

    return ThemeData(
      brightness: brightness,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: brightness == Brightness.light ? Colors.white : Colors.grey[900],

      // Creamos la paleta de colores para usar con ThemeData
      primarySwatch: primarySwatch,

      // Configuración de la fuente global (Google Fonts)
      textTheme: GoogleFonts.poppinsTextTheme(
        brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ),

      // Estilo de botones elevados
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // Usamos el color primario que definiste
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      // Estilo de la barra de aplicación
      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      // Color de los íconos si no se especifica
      iconTheme: IconThemeData(
        color: brightness == Brightness.light ? Colors.black87 : Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escuchamos los cambios en el proveedor de ajustes
    final settingsProvider = context.watch<SettingsProvider>();

    // El factor de escala de texto actual
    final double currentTextFactor = settingsProvider.fontSizeFactor;

    return MaterialApp.router(
      title: 'QR Shield',

      // --- 1. Configuración del Tema ---
      themeMode: settingsProvider.themeMode,
      // Tema Claro (usamos nuestra función)
      theme: _buildTheme(Brightness.light, currentTextFactor),
      // Tema Oscuro (usamos nuestra función, ajustando el brillo)
      darkTheme: _buildTheme(Brightness.dark, currentTextFactor),

      // --- 2. Configuración del Texto (TextScaler) ---
      builder: (context, child) {
        // Aplica el factor de escala de la fuente a toda la aplicación
        final mediaQuery = MediaQuery.of(context);
        final newMediaQuery = mediaQuery.copyWith(
          textScaler: TextScaler.linear(currentTextFactor),
        );
        return MediaQuery(
          data: newMediaQuery,
          child: child!,
        );
      },

      // --- 3. Configuración del Idioma (Localización) ---
      locale: settingsProvider.locale, // Usa el locale seleccionado
      supportedLocales: SettingsProvider.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        // Aquí agregarías tu delegado AppLocalizations.delegate cuando lo crees
      ],

      routerConfig: appRouter,
    );
  }
}