import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';    // <-- NUEVA IMPORTACIÓN
import '../features/auth/presentation/register_screen.dart'; // <-- RENOMBRADA
import '../features/home/presentation/home_screen.dart';
import '../features/scanner/presentation/scan_screen.dart';
import '../features/shield/domain/risk_level.dart';
import '../features/shield/presentation/result_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/scan',
      name: 'scan',
      builder: (context, state) => const ScanScreen(),
    ),
    // --- RUTAS DE AUTENTICACIÓN ---
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(), // Usa RegisterScreen
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(), // Usa LoginScreen
    ),
    // -----------------------------
    GoRoute(
      path: '/result',
      name: 'result',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;

        final result = data?['result'] ?? '';
        final risk = data?['risk'] as RiskLevel? ?? RiskLevel.dangerous;

        return ResultScreen(result: result, risk: risk);
      },
    ),
  ],
);