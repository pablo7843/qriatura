import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';

import '../features/home/presentation/home_screen.dart';
import '../features/scanner/presentation/scan_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shield/presentation/result_screen.dart';
import '../features/shield/domain/risk_level.dart';
import '../features/profile/presentation/profile_screen.dart';

final supabase = Supabase.instance.client;

// Configuración de GoRouter
final appRouter = GoRouter(
  initialLocation: '/',

  routes: [

    // --- 1. RUTAS DE AUTENTICACIÓN (LOGIN/REGISTER) ---
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
      // Lógica: Si el usuario ya está logueado, no debe ver la pantalla de login/register.
      redirect: (context, state) {
        final loggedIn = supabase.auth.currentUser != null;
        if (loggedIn) {
          return '/'; // Lo mandamos al Home
        }
        return null;
      },
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
      // Lógica: Si el usuario ya está logueado, no debe ver la pantalla de login/register.
      redirect: (context, state) {
        final loggedIn = supabase.auth.currentUser != null;
        if (loggedIn) {
          return '/';
        }
        return null;
      },
    ),

    // --- 2. RUTA PRINCIPAL (Home - ABIERTA) ---
    GoRoute(
      path: '/', // Path principal (Home)
      name: 'home',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: HomeScreen(),
      ),
      // No hay redirección forzosa aquí. El Home es accesible por todos.

      routes: [
        GoRoute(
          path: 'scan',
          name: 'scan',
          builder: (context, state) => const ScanScreen(),
        ),
        GoRoute(
          path: 'result',
          name: 'result',
          builder: (context, state) => ResultScreen(
            result: (state.extra as Map<String, dynamic>)['result'] as String,
            risk: (state.extra as Map<String, dynamic>)['risk'] as RiskLevel,
          ),
        ),

        // ** RUTA PROTEGIDA: PERFIL **
        GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
            redirect: (context, state) {
              final loggedIn = supabase.auth.currentUser != null;
              if (!loggedIn) {
                // Si no está logueado, lo enviamos a login para que se autentique.
                return '/login';
              }
              return null;
            }
        ),

        // ** RUTA PROTEGIDA: HISTORIAL (Asumiendo que existe) **
        GoRoute(
            path: 'history',
            name: 'history',
            builder: (context, state) => const Placeholder(), // Sustituir por la pantalla de Historial
            redirect: (context, state) {
              final loggedIn = supabase.auth.currentUser != null;
              if (!loggedIn) {
                // Si no está logueado, lo enviamos a login.
                return '/login';
              }
              return null;
            }
        ),
        GoRoute(
          path: 'settings', // Path: /settings
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);