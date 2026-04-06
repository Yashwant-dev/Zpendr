import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zpendr/core/widgets/layout/app_shell.dart';
import 'package:zpendr/features/goals/presentation/screens/goal_screen.dart';
import 'package:zpendr/features/home/screens/home_screen.dart';
import 'package:zpendr/features/insights/presentation/screens/insights_screen.dart';
import 'package:zpendr/features/transactions/presentation/screens/transaction_screen.dart';
import 'package:zpendr/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:zpendr/features/onboarding/presentation/screens/user_details_screen.dart';
import 'package:hive/hive.dart';

late final GoRouter router;

void setupRouter() {
  final box = Hive.box('settings');
  final bool hasCompletedOnboarding = box.get(
    'hasCompletedOnboarding',
    defaultValue: false,
  );

  router = GoRouter(
    initialLocation: hasCompletedOnboarding ? '/home' : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/user-details',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const UserDetailsScreen(),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fade = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            );
            final slide = Tween(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ));
            return FadeTransition(
              opacity: fade,
              child: SlideTransition(position: slide, child: child),
            );
          },
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/transactions',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TransactionScreen()),
          ),
          GoRoute(
            path: '/goals',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: GoalScreen()),
          ),
          GoRoute(
            path: '/insights',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: InsightsScreen()),
          ),
        ],
      ),
    ],
  );
}
