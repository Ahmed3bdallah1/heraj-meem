import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/service/auth_service.dart';
import '../../../core/service/local_data_manager.dart';
import '../../../features/auth/presentation/view/login_page.dart';
import '../../../features/auth/presentation/view/otp_register_page.dart';
import '../../../main.dart';
import 'create_account_dialog.dart';
import 'guest_action.dart';

export 'guest_action.dart';

/// True when nobody is signed in. Safe to call outside widgets.
bool get isGuest => providerContainer.read(isGuestProvider);

/// Guards an action that needs an account.
///
/// Signed-in users get `true` immediately. Guests see [CreateAccountDialog];
/// if they sign up or log in from it they are brought back to the current
/// screen and this returns `true`, so the caller can carry on with the action.
///
/// ```dart
/// if (!await requireAccount(GuestAction.message)) return;
/// ```
Future<bool> requireAccount(GuestAction action) async {
  if (!isGuest) return true;

  GuestAnalytics.log('guest_prompt_shown', action);
  GuestReturnRoute.remember();
  final choice = await CreateAccountDialog.show(action);

  switch (choice) {
    case GuestPromptChoice.createAccount:
      GuestAnalytics.log('guest_prompt_create_account', action);
      await openSignUp(fromPrompt: true);
    case GuestPromptChoice.login:
      GuestAnalytics.log('guest_prompt_login', action);
      await openLogin(fromPrompt: true);
    case null:
      GuestAnalytics.log('guest_prompt_dismissed', action);
      GuestReturnRoute.clear();
      return false;
  }

  GuestReturnRoute.clear();
  final signedIn = !isGuest;
  if (signedIn) GuestAnalytics.log('guest_converted', action);
  return signedIn;
}

/// Opens sign-up. With [fromPrompt] the user returns to the current screen
/// after signing up instead of being sent to Home.
Future<void> openSignUp({bool fromPrompt = false}) async {
  if (!fromPrompt) GuestReturnRoute.remember();
  await Get.to(() => const OtpRegisterPage());
  if (!fromPrompt) GuestReturnRoute.clear();
}

/// Opens login on top of the current screen (back button returns here).
Future<void> openLogin({bool fromPrompt = false}) async {
  if (!fromPrompt) GuestReturnRoute.remember();
  await Get.to(() => const LoginPage());
  if (!fromPrompt) GuestReturnRoute.clear();
}

/// Starts guest mode from the login page.
Future<void> startGuestMode() async {
  await dataManager.setGuestMode(true);
  GuestAnalytics.log('guest_mode_started');
}

/// Remembers which screen a guest was on when they started signing up,
/// so the auth flow can return there instead of resetting to Home.
abstract class GuestReturnRoute {
  static Route<dynamic>? _route;

  static void remember() => _route = Get.rawRoute;

  static void clear() => _route = null;

  /// Pops back to the remembered screen. Returns false (and does nothing)
  /// when there is no remembered screen or it is no longer on the stack;
  /// the caller should then fall back to its normal navigation.
  static bool returnIfPending() {
    final route = _route;
    _route = null;
    if (route == null || !route.isActive) return false;
    Get.until((r) => r == route);
    return true;
  }
}

abstract class GuestAnalytics {
  static void log(String event, [GuestAction? action]) {
    try {
      FirebaseAnalytics.instance.logEvent(
        name: event,
        parameters:
            action == null ? null : {'action': action.analyticsName},
      );
    } catch (_) {
      // Analytics must never break navigation.
    }
  }
}
