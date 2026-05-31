import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_router.dart';
import 'l10n/app_localizations.dart';
import 'providers/settings_provider.dart';

const supabaseUrl = 'https://posjjceqvyixaqixhuoh.supabase.co';
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBvc2pqY2VxdnlpeGFxaXhodW9oIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUyODUxMDMsImV4cCI6MjA4MDg2MTEwM30.dvVYTFrViET7jJCM4SxqL2nOLEvL1QQIUQ-FS90z0f0';

const Color _primaryColor = Color(0xFF3D5AFE);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(
    ChangeNotifierProvider(
      create: (_) => SettingsProvider()..loadSettings(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _buildTheme(Brightness brightness, double textScaleFactor) {
    final isDark = brightness == Brightness.dark;

    final base = isDark ? ThemeData.dark() : ThemeData.light();

    return ThemeData(
      brightness: brightness,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0F1123) : const Color(0xFFF5F7FF),

      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: brightness,
        surface: isDark ? const Color(0xFF1A1D35) : Colors.white,
      ),

      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: isDark ? const Color(0xFFE8EAFF) : const Color(0xFF1A1D35),
        displayColor: isDark ? Colors.white : const Color(0xFF0A0E1A),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.2,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF1A1D35) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF2E3356) : const Color(0xFFE0E4FF),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _primaryColor.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primaryColor, width: 2),
        ),
      ),

      iconTheme: IconThemeData(
        color: isDark ? Colors.white70 : Colors.black87,
      ),

      dividerTheme: DividerThemeData(
        color: isDark ? const Color(0xFF2E3356) : const Color(0xFFE0E4FF),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final double currentTextFactor = settingsProvider.fontSizeFactor;

    return MaterialApp.router(
      title: 'QR Shield',
      themeMode: settingsProvider.themeMode,
      theme: _buildTheme(Brightness.light, currentTextFactor),
      darkTheme: _buildTheme(Brightness.dark, currentTextFactor),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: TextScaler.linear(currentTextFactor)),
          child: child!,
        );
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: settingsProvider.locale,
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null) {
          for (var supported in supportedLocales) {
            if (supported.languageCode == locale.languageCode) return supported;
          }
        }
        return supportedLocales.first;
      },
      routerConfig: appRouter,
    );
  }
}
