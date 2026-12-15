import 'package:flutter/foundation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Native Sign in with Apple (iOS). Returns Apple's identity token (a JWT whose
/// audience is the app bundle id) for the backend to verify.
class AppleSignInService {
  Future<AppleIdTokenResult> signInAndGetIdToken() async {
    try {
      if (!await SignInWithApple.isAvailable()) {
        return AppleIdTokenResult(
          success: false,
          error: 'Sign in with Apple is not available on this device',
        );
      }

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        return AppleIdTokenResult(
          success: false,
          error: 'Failed to retrieve identityToken from Apple Sign-In',
        );
      }
      return AppleIdTokenResult(
        success: true,
        idToken: idToken,
        email: credential.email,
        givenName: credential.givenName,
        familyName: credential.familyName,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return AppleIdTokenResult(success: false, cancelled: true);
      }
      // 1000 (unknown) usually means the capability/entitlement is missing or
      // the provisioning profile is stale.
      debugPrint('Apple sign-in error ${e.code}: ${e.message}');
      return AppleIdTokenResult(
        success: false,
        error: 'Apple Sign In Error: ${e.message}',
      );
    } catch (e) {
      return AppleIdTokenResult(
        success: false,
        error: 'Apple Sign In Error: $e',
      );
    }
  }
}

class AppleIdTokenResult {
  final bool success;
  final bool cancelled;
  final String? idToken;
  final String? email;
  final String? givenName;
  final String? familyName;
  final String? error;

  AppleIdTokenResult({
    required this.success,
    this.cancelled = false,
    this.idToken,
    this.email,
    this.givenName,
    this.familyName,
    this.error,
  });
}
