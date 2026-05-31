import 'package:flutter/material.dart';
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
import '../../features/tools/presentation/tools_screen.dart';
import '../../features/tools/presentation/url_inspector_screen.dart';
import '../../features/tools/presentation/hash_generator_screen.dart';
import '../../features/tools/presentation/text_encoder_screen.dart';
import '../../features/tools/presentation/qr_generator_screen.dart';
import '../../utils/qr_type_detector.dart';

final supabase = Supabase.instance.client;

CustomTransitionPage buildPageWithDefaultTransition({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 280),
  );
}

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) => buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: const LoginScreen(),
      ),
      redirect: (context, state) =>
          supabase.auth.currentUser != null ? '/' : null,
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      pageBuilder: (context, state) => buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: const RegisterScreen(),
      ),
      redirect: (context, state) =>
          supabase.auth.currentUser != null ? '/' : null,
    ),
    GoRoute(
      path: '/',
      name: 'home',
      pageBuilder: (context, state) => buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: const HomeScreen(),
      ),
      routes: [
        GoRoute(
          path: 'scan',
          name: 'scan',
          pageBuilder: (context, state) => buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: const ScanScreen(),
          ),
        ),
        GoRoute(
          path: 'result',
          name: 'result',
          pageBuilder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            return buildPageWithDefaultTransition(
              context: context,
              state: state,
              child: ResultScreen(
                result: extra['result'] as String,
                risk: extra['risk'] as RiskLevel,
                threat: extra['threat'] as String? ?? 'none',
                qrType: extra['qrType'] as QRContentType? ?? QRContentType.text,
              ),
            );
          },
        ),
        GoRoute(
          path: 'profile',
          name: 'profile',
          pageBuilder: (context, state) => buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: const ProfileScreen(),
          ),
          redirect: (context, state) =>
              supabase.auth.currentUser == null ? '/' : null,
        ),
        GoRoute(
          path: 'history',
          name: 'history',
          pageBuilder: (context, state) => buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: const HistoryScreen(),
          ),
          redirect: (context, state) =>
              supabase.auth.currentUser == null ? '/login' : null,
          routes: [
            GoRoute(
              path: ':id',
              name: 'history_detail',
              pageBuilder: (context, state) {
                final id =
                    int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
                return buildPageWithDefaultTransition(
                  context: context,
                  state: state,
                  child: HistoryDetailScreen(scanId: id),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: 'settings',
          name: 'settings',
          pageBuilder: (context, state) => buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: const SettingsScreen(),
          ),
        ),

        // ── Security Tools ───────────────────────────────────────────────
        GoRoute(
          path: 'tools',
          name: 'tools',
          pageBuilder: (context, state) => buildPageWithDefaultTransition(
            context: context, state: state, child: const ToolsScreen()),
          routes: [
            GoRoute(
              path: 'url-inspector',
              name: 'tool_url_inspector',
              pageBuilder: (context, state) => buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: const UrlInspectorScreen(),
              ),
            ),
            GoRoute(
              path: 'hash',
              name: 'tool_hash',
              pageBuilder: (context, state) => buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: const HashGeneratorScreen(),
              ),
            ),
            GoRoute(
              path: 'encoder',
              name: 'tool_encoder',
              pageBuilder: (context, state) => buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: const TextEncoderScreen(),
              ),
            ),
            GoRoute(
              path: 'qr-gen',
              name: 'tool_qr_gen',
              pageBuilder: (context, state) => buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: const QrGeneratorScreen(),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
