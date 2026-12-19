import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Native Sign in with Apple (iOS). The backend issues a one-time nonce; Apple
/// must receive its lowercase-hex SHA-256 and signs that into the identity
/// token, which is what the backend verifies.
class AppleSignInService {
  static String _sha256Hex(String input) =>
      sha256.convert(utf8.encode(input)).toString();

  Future<AppleIdTokenResult> signIn({required String rawNonce}) async {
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
        nonce: _sha256Hex(rawNonce),
      );

      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        return AppleIdTokenResult(
          success: false,
          error: 'Failed to retrieve identityToken from Apple Sign-In',
        );
      }

      // Apple only returns the name the first time the user authorizes the app.
      final fullName = [credential.givenName, credential.familyName]
          .whereType<String>()
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .join(' ');

      return AppleIdTokenResult(
        success: true,
        idToken: idToken,
        fullName: fullName.isEmpty ? null : fullName,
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
  final String? fullName;
  final String? error;

  AppleIdTokenResult({
    required this.success,
    this.cancelled = false,
    this.idToken,
    this.fullName,
    this.error,
  });
}
