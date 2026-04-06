import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routing/app_routes.dart';
import '../state/auth_controller.dart';
import '../state/theme_controller.dart';
import '../repositories/onboarding_repository.dart';

/// Startup gate that decides whether to show onboarding, auth, or the app.
class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  bool _didRoute = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final theme = context.watch<ThemeController>();
    final onboardingRepo = context.read<OnboardingRepository>();

    if (!_didRoute && !auth.isLoading) {
      _didRoute = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final seen = await onboardingRepo.isSeen();
        if (!context.mounted) return;

        if (!seen) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
          return;
        }
        if (!auth.isAuthenticated) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
          return;
        }
        Navigator.of(context).pushReplacementNamed(AppRoutes.shell);
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.savings,
                  color: Theme.of(context).colorScheme.primary,
                  size: 34,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Preparing Minto…',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 220,
                child: LinearProgressIndicator(
                  value: auth.isLoading ? null : 1,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Theme: ${theme.mode.name}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
