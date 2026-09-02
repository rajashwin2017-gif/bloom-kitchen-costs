import 'dart:developer' as dev;
import 'dart:io' show Platform;

import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/app_release.dart';

enum UpdateSeverity {
  /// Installed build is current — nothing to show.
  none,

  /// A newer build exists; prompt is dismissible.
  optional,

  /// Installed build is below the required minimum; prompt blocks the app.
  required,
}

class UpdateCheck {
  final UpdateSeverity severity;

  /// The store release the check compared against. Null only when [severity]
  /// is [UpdateSeverity.none] because the check couldn't run.
  final AppRelease? release;

  /// The build number currently installed.
  final int currentBuild;

  const UpdateCheck._(this.severity, this.release, this.currentBuild);

  const UpdateCheck.none() : this._(UpdateSeverity.none, null, 0);

  /// For widget tests and the debug `forceUpdate` preview hook (see app.dart).
  const UpdateCheck.forTest(UpdateSeverity severity, AppRelease release)
      : this._(severity, release, 1);

  bool get isBlocking => severity == UpdateSeverity.required;
}

/// Decides whether to nudge (or force) the user to update, by comparing the
/// installed build number against the `app_releases` row for this platform.
///
/// Every failure path resolves to [UpdateCheck.none] — a flaky network or a
/// missing config row must never wedge the app behind a prompt.
class UpdateService {
  UpdateService(this._supabase);

  final SupabaseClient _supabase;

  static const _iosFallbackUrl = 'https://apps.apple.com/app/id6797407857';
  static const _androidFallbackUrl =
      'https://play.google.com/store/apps/details?id=com.potato.zenchef';

  String? get _platformKey {
    if (Platform.isIOS) return 'ios';
    if (Platform.isAndroid) return 'android';
    return null; // macOS/web/desktop — no store prompt
  }

  /// Store URL for [release], falling back to the platform's canonical
  /// listing when the row's `store_url` is blank.
  String storeUrlFor(AppRelease? release) {
    final fromRow = release?.storeUrl.trim() ?? '';
    if (fromRow.isNotEmpty) return fromRow;
    return Platform.isIOS ? _iosFallbackUrl : _androidFallbackUrl;
  }

  Future<UpdateCheck> check() async {
    final key = _platformKey;
    if (key == null) return const UpdateCheck.none();

    try {
      final info = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(info.buildNumber) ?? 0;
      if (currentBuild == 0) return const UpdateCheck.none();

      final row = await _supabase
          .from('app_releases')
          .select()
          .eq('platform', key)
          .maybeSingle();
      if (row == null) return const UpdateCheck.none();

      final release = AppRelease.fromJson(row);

      if (currentBuild < release.minBuild) {
        return UpdateCheck._(UpdateSeverity.required, release, currentBuild);
      }
      if (currentBuild < release.latestBuild) {
        return UpdateCheck._(UpdateSeverity.optional, release, currentBuild);
      }
      return const UpdateCheck.none();
    } catch (e, s) {
      dev.log('Update check skipped: $e', name: 'UpdateService', stackTrace: s);
      return const UpdateCheck.none();
    }
  }
}
