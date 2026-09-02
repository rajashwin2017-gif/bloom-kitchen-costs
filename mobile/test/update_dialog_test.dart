import 'package:costchef_mobile/core/widgets/update_dialog.dart';
import 'package:costchef_mobile/data/models/app_release.dart';
import 'package:costchef_mobile/services/update_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _release = AppRelease(
  platform: 'ios',
  minBuild: 5,
  latestBuild: 9,
  latestVersion: '1.4.0',
  storeUrl: 'https://example.com/store',
  notes: 'What is new.',
);

Future<void> _open(WidgetTester tester, UpdateCheck check) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showUpdateDialog(context, check, 'https://example.com/store'),
          child: const Text('go'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

void main() {
  group('AppRelease.fromJson', () {
    test('reads snake_case columns and blanks notes', () {
      final r = AppRelease.fromJson({
        'platform': 'android',
        'min_build': 3,
        'latest_build': 7,
        'latest_version': '2.0.0',
        'store_url': 'https://play',
        'notes': '   ',
      });
      expect(r.minBuild, 3);
      expect(r.latestBuild, 7);
      expect(r.notes, isNull);
    });
  });

  group('showUpdateDialog', () {
    testWidgets('optional: has "Not now", dismisses on tap', (tester) async {
      await _open(tester, const UpdateCheck.forTest(UpdateSeverity.optional, _release));

      expect(find.text('Update available'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Update available'), findsNothing);
    });

    testWidgets('required: no "Not now", barrier tap does not dismiss', (tester) async {
      await _open(tester, const UpdateCheck.forTest(UpdateSeverity.required, _release));

      expect(find.text('Update required'), findsOneWidget);
      expect(find.text('Not now'), findsNothing);

      // Tap top-left corner (outside the dialog) — should stay put.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Update required'), findsOneWidget);
    });
  });
}
