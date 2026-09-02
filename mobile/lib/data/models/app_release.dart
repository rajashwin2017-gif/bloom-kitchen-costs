/// Mirrors one row of the `app_releases` table — remote config for the
/// in-app update prompt. See supabase/migrations/*_app_releases.sql.
class AppRelease {
  /// 'ios' or 'android'.
  final String platform;

  /// Builds below this must update before they can use the app.
  final int minBuild;

  /// Latest build in the store. Builds below this see a dismissible prompt.
  final int latestBuild;

  /// Human-readable version string of the latest build, e.g. "1.2.0".
  final String latestVersion;

  /// Store listing URL to send the user to. Empty falls back to a platform
  /// default in [UpdateService].
  final String storeUrl;

  /// Optional "what's new" copy shown in the dialog.
  final String? notes;

  const AppRelease({
    required this.platform,
    required this.minBuild,
    required this.latestBuild,
    required this.latestVersion,
    required this.storeUrl,
    this.notes,
  });

  factory AppRelease.fromJson(Map<String, dynamic> json) => AppRelease(
        platform: json['platform'] as String,
        minBuild: (json['min_build'] as num?)?.toInt() ?? 0,
        latestBuild: (json['latest_build'] as num?)?.toInt() ?? 0,
        latestVersion: (json['latest_version'] as String?) ?? '',
        storeUrl: (json['store_url'] as String?) ?? '',
        notes: (json['notes'] as String?)?.trim().isEmpty ?? true ? null : (json['notes'] as String).trim(),
      );
}
