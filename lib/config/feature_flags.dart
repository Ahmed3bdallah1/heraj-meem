/// Backend-gated features. Keep `false` until the Baho backend team confirms
/// the OTP-dependent phone flows are enabled (they answer 503 FEATURE_DISABLED).
class FeatureFlags {
  static const bool addPhoneEnabled = false;

  /// Shows the Sign in with Apple button (iOS only). Needs the backend
  /// `auth/apple` endpoint.
  static const bool appleSignInEnabled = true;
}
