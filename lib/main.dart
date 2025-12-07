import 'package:flutter/material.dart';
import 'package:qr_shield/app/app_router.dart';

void main() {
  runApp(const QRShield());
}

class QRShield extends StatelessWidget {
  const QRShield({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: "QR Shield",
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF3D5AFE),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: "Poppins",
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3D5AFE),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 1,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: "Poppins",
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
