import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../config/api_path.dart';

class GoogleSignInService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _googleSignIn.initialize(
      serverClientId: ApiPath.googleSignInServerClientId,
    );
    _initialized = true;
  }

  /// Opens the Google account sheet and returns the Google ID token
  /// (the only value the Baho backend accepts). The user closing the sheet
  /// yields [GoogleIdTokenResult.cancelled], not an error.
  Future<GoogleIdTokenResult> signInAndGetIdToken() async {
    try {
      await _ensureInitialized();
      final account = await _googleSignIn.authenticate(
        scopeHint: ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const GoogleIdTokenResult(
          success: false,
          error: 'Google returned no idToken',
        );
      }
      return GoogleIdTokenResult(success: true, idToken: idToken);
    } on GoogleSignInException catch (e) {
      // On Android, some config errors (missing SHA-1, wrong serverClientId)
      // surface as "canceled", so keep a trace in debug builds.
      debugPrint('GoogleSignIn failed: ${e.code.name} ${e.description}');
      // "Account reauth failed" (16) also arrives as canceled but is not the
      // user backing out: the device's Google account needs re-verifying.
      final reauth = (e.description ?? '').toLowerCase().contains('reauth');
      if (e.code == GoogleSignInExceptionCode.canceled && !reauth) {
        return const GoogleIdTokenResult(success: false, cancelled: true);
      }
      return GoogleIdTokenResult(
        success: false,
        error: 'Google Sign In Error: ${e.code.name}',
      );
    } catch (e) {
      return GoogleIdTokenResult(
        success: false,
        error: 'Google Sign In Error: $e',
      );
    }
  }

  /// A fresh token for the CREATE step; the first one may be minutes old.
  Future<GoogleIdTokenResult> getFreshIdToken() async {
    try {
      await _ensureInitialized();
      final account = await _googleSignIn.attemptLightweightAuthentication();
      final idToken = account?.authentication.idToken;
      if (idToken != null && idToken.isNotEmpty) {
        return GoogleIdTokenResult(success: true, idToken: idToken);
      }
    } catch (_) {}
    return signInAndGetIdToken();
  }

  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await _googleSignIn.signOut();
    } catch (_) {}
  }
}

class GoogleIdTokenResult {
  final bool success;
  final bool cancelled;
  final String? idToken;
  final String? error;

  const GoogleIdTokenResult({
    required this.success,
    this.cancelled = false,
    this.idToken,
    this.error,
  });
}
