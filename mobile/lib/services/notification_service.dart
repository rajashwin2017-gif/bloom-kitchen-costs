import 'dart:developer' as dev;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/models/ingredient.dart';
import '../data/models/unit.dart';
import '../core/utils/stock_helpers.dart';

/// Device-local low-stock alerts. There is no push infrastructure on the
/// backend (the website has no notifications at all), so this deliberately
/// stays 100% client-side: it just watches ingredient stock levels already
/// loaded by KitchenBloc and fires a local notification when one crosses
/// at/below its threshold — no server changes required.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Ingredient ids we've already alerted on for the current low-stock
  /// "episode", so we don't re-notify every time state rebuilds. Cleared
  /// once stock recovers above threshold.
  final Set<String> _alertedIds = {};

  Future<void> init() async {
    if (_initialized) return;
    dev.log('Initializing NotificationService...', name: 'NotificationService');
    try {
      // Must match android:icon in AndroidManifest (@mipmap/launcher_icon).
      const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');
      const iosSettings = DarwinInitializationSettings();
      await _plugin.initialize(
        const InitializationSettings(android: androidSettings, iOS: iosSettings),
      );
      await _requestPermission();
      _initialized = true;
      dev.log('NotificationService initialized', name: 'NotificationService');
    } catch (e, st) {
      // Don't block app launch if notifications fail to set up.
      dev.log(
        'NotificationService init failed: $e',
        name: 'NotificationService',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<void> _requestPermission() async {
    await Permission.notification.request();
  }

  /// Call whenever KitchenBloc's ingredient list changes. Diffs against
  /// what's already been alerted so a rebuild doesn't spam notifications.
  Future<void> checkLowStock(List<Ingredient> ingredients) async {
    if (!_initialized) return;

    final currentlyLow = <String>{};
    for (final ing in ingredients) {
      final level = getAlertLevel(ing.stock, ing.lowStockThreshold);
      if (level == AlertLevel.critical || level == AlertLevel.warning) {
        currentlyLow.add(ing.id);
        if (!_alertedIds.contains(ing.id)) {
          await _notify(ing, level);
        }
      }
    }
    _alertedIds
      ..clear()
      ..addAll(currentlyLow);
  }

  /// Fired once a CSV export has actually been saved or shared (not when the
  /// user backs out of the share sheet). Gives a persistent record of the
  /// export, mirroring the in-app snackbar.
  Future<void> notifyExport(String label, {int rowCount = 0}) async {
    if (!_initialized) return;
    final body = rowCount > 0
        ? '$rowCount $label row(s) exported to CSV.'
        : '$label data exported to CSV.';
    await _plugin.show(
      'export:$label'.hashCode,
      'Export complete',
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'export_channel',
          'Data exports',
          channelDescription: 'Notifies when a CSV export has been generated',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        // Present even while the app is foregrounded — the export is
        // triggered from inside the app, so the user is looking at it.
        iOS: DarwinNotificationDetails(
          presentBanner: true,
          presentList: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> _notify(Ingredient ingredient, AlertLevel level) async {
    dev.log('Triggering notification for ${ingredient.name} (Level: $level)', name: 'NotificationService');
    final title = level == AlertLevel.critical ? 'Critical stock: ${ingredient.name}' : 'Low stock: ${ingredient.name}';
    final body =
        '${ingredient.name} is at ${ingredient.stock} ${ingredient.unit.value} (threshold ${ingredient.lowStockThreshold} ${ingredient.unit.value})';

    await _plugin.show(
      ingredient.id.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'low_stock_channel',
          'Low stock alerts',
          channelDescription: 'Notifies when an ingredient drops at or below its low-stock threshold',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
