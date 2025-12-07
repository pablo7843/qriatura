import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/scanner/presentation/scan_screen.dart';
import '../features/shield/presentation/result_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'scan',
      builder: (context, state) => const ScanScreen(),
    ),
    GoRoute(
      path: '/result',
      name: 'result',
      builder: (context, state) {
        // Recibimos datos usando 'extra'
        final data = state.extra as Map<String, dynamic>?;

        final result = data?['result'] ?? '';
        final isSafe = data?['isSafe'] ?? false;

        return ResultScreen(result: result, isSafe: isSafe);
      },
    ),
  ],
);
