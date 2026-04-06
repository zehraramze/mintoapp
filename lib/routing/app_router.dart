import 'package:flutter/material.dart';

import '../screens/app_shell.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/goals/achievements_screen.dart';
import '../screens/goals/budgets_screen.dart';
import '../screens/insights/category_detail_screen.dart';
import '../screens/insights/monthly_report_screen.dart';
import '../screens/insights/recurring_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/startup_screen.dart';
import 'app_routes.dart';

/// Centralized router for navigation and custom route transitions.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.startup:
        return _fade(settings, const StartupScreen());
      case AppRoutes.onboarding:
        return _slideUp(settings, const OnboardingScreen());
      case AppRoutes.login:
        return _fade(settings, const LoginScreen());
      case AppRoutes.signup:
        return _fade(settings, const SignupScreen());
      case AppRoutes.shell:
        return _fade(settings, const AppShell());
      case AppRoutes.categoryDetail:
        final args = settings.arguments;
        if (args is CategoryDetailArgs) {
          return _sharedAxis(settings, CategoryDetailScreen(args: args));
        }
        return _fade(settings, const StartupScreen());
      case AppRoutes.budgets:
        return _sharedAxis(settings, const BudgetsScreen());
      case AppRoutes.achievements:
        return _sharedAxis(settings, const AchievementsScreen());
      case AppRoutes.monthlyReport:
        return _sharedAxis(settings, const MonthlyReportScreen());
      case AppRoutes.recurring:
        return _sharedAxis(settings, const RecurringScreen());
    }

    return _fade(settings, const StartupScreen());
  }

  static PageRouteBuilder<void> _fade(RouteSettings settings, Widget child) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  static PageRouteBuilder<void> _slideUp(RouteSettings settings, Widget child) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  static PageRouteBuilder<void> _sharedAxis(
    RouteSettings settings,
    Widget child,
  ) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final a = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final b = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(a),
          child: FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(
                begin: Offset.zero,
                end: const Offset(-0.04, 0),
              ).animate(b),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
