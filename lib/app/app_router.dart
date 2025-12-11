import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/scanner/presentation/scan_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shield/presentation/result_screen.dart';
import '../../features/shield/domain/risk_level.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/history/presentation/history_detail_screen.dart';

final supabase = Supabase.instance.client;

final appRouter = GoRouter(
  initialLocation: '/',

  routes: [

    // --- RUTAS DE AUTENTICACIÓN ---
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
      redirect: (context, state) {
        final loggedIn = supabase.auth.currentUser != null;
        if (loggedIn) {
          return '/';
        }
        return null;
      },
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
      redirect: (context, state) {
        final loggedIn = supabase.auth.currentUser != null;
        if (loggedIn) {
          return '/';
        }
        return null;
      },
    ),

    // --- RUTA PRINCIPAL ---
    GoRoute(
      path: '/',
      name: 'home',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: HomeScreen(),
      ),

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
                return '/';
              }
              return null;
            }
        ),

        // ** RUTA PROTEGIDA: HISTORIAL **
        GoRoute(
          path: 'history',
          name: 'history',
          builder: (context, state) => const HistoryScreen(),
          redirect: (context, state) {
            final loggedIn = supabase.auth.currentUser != null;
            if (!loggedIn) {
              return '/login';
            }
            return null;
          },

          routes: [
            GoRoute(
              path: ':id', // Ejemplo: /history/123
              name: 'history_detail',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
                return HistoryDetailScreen(scanId: id);
              },
            ),
          ],
        ),

        GoRoute(
          path: 'settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);