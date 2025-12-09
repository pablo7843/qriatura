import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_router.dart';

const supabaseUrl = 'https://posjjceqvyixaqixhuoh.supabase.co';
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBvc2pqY2VxdnlpeGFxaXhodW9oIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUyODUxMDMsImV4cCI6MjA4MDg2MTEwM30.dvVYTFrViET7jJCM4SxqL2nOLEvL1QQIUQ-FS90z0f0';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- INICIALIZACIÓN DE SUPABASE ---
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  // ---------------------------------

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'QR Shield',
      routerConfig: appRouter,
      theme: ThemeData(
        primaryColor: const Color(0xFF3D5AFE),
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.poppinsTextTheme(),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3D5AFE),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF3D5AFE),
          centerTitle: true,
        ),
      ),
    );
  }
}