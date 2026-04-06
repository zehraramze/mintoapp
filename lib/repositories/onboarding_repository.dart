import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';

/// Stores onboarding completion state.
class OnboardingRepository {
  Future<bool> isSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.storageKeyOnboardingSeen) ?? false;
  }

  Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.storageKeyOnboardingSeen, true);
  }
}

