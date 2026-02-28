import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/onboarding/presentation/onboarding_notifier.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/shell/presentation/shell_screen.dart';

part 'app_router.g.dart';

// ── Route names ────────────────────────────────────────────────────────────

abstract class AppRoutes {
  static const onboarding = '/onboarding';
  static const dashboard  = '/dashboard';
}

// ── Router provider ────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final isComplete = ref.watch(isOnboardingCompleteProvider);

  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    redirect: (context, state) {
      // While we're checking, stay put
      if (isComplete.isLoading) return null;

      final done = isComplete.valueOrNull ?? false;
      final onOnboarding = state.matchedLocation == AppRoutes.onboarding;

      // Not done and not on onboarding → send to onboarding
      if (!done && !onOnboarding) return AppRoutes.onboarding;

      // Done and still on onboarding → send to dashboard
      if (done && onOnboarding) return AppRoutes.dashboard;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, __) => const ShellScreen(),
      ),
    ],
  );
}