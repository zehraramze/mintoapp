import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'routing/app_router.dart';
import 'routing/app_routes.dart';
import 'state/theme_controller.dart';

class MintoApp extends StatelessWidget {
  const MintoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return AppTheme.builder(
      child: (light, dark) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(light),
          darkTheme: AppTheme.dark(dark),
          themeMode: themeController.mode,
          initialRoute: AppRoutes.startup,
          onGenerateRoute: AppRouter.onGenerateRoute,
        );
      },
    );
  }
}
