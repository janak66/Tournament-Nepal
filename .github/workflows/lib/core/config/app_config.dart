/// Central application configuration.
///
/// Set [isDemoMode] to `false` only after adding `google-services.json`,
/// running `flutterfire configure`, and deploying the Firebase backend
/// (`firestore.rules`, `storage.rules`, `functions/`).
class AppConfig {
  AppConfig._();

  static const String appName = 'Tournament Nepal';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';

  /// When true, the app uses the local reactive in-memory demo backend
  /// so every screen, form, filter, wallet ledger, contest workflow, and
  /// admin dashboard works out of the box without exposing credentials.
  static const bool isDemoMode = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: true,
  );

  /// Nepal Standard Time offset (UTC+05:45).
  static const Duration nptOffset = Duration(hours: 5, minutes: 45);
  static const String nptTimeZoneName = 'Asia/Kathmandu';

  /// Referral bonus defaults (overridable by admin_settings in Firestore).
  static const double defaultReferralBonusNpr = 25.0;
  static const double minWithdrawalNpr = 100.0;
  static const double minDepositNpr = 20.0;

  static const String supportEmail = 'support@tournamentnepal.com';
  static const String discordUrl = 'https://discord.gg/tournamentnepal';
}
