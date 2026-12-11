/// Single source of truth for app identity values used across the UI.
abstract final class AppInfo {
  /// Version shown in the drawer and footer. Keep in sync with the
  /// `version` field in `pubspec.yaml` (currently 4.3.2+92).
  static const version = '4.3.2';

  /// Play Store listing used by the "Rate Us" action.
  static const playStoreAppId = 'com.electricitybillpakistan';

  static Uri get playStoreMarketUri =>
      Uri.parse('market://details?id=$playStoreAppId');

  static Uri get playStoreWebUri => Uri.parse(
    'https://play.google.com/store/apps/details?id=$playStoreAppId',
  );
}
