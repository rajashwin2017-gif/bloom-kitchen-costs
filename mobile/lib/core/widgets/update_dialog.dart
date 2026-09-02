import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/update_service.dart';

/// Native-styled update prompt: a [CupertinoAlertDialog] on iOS/macOS, a
/// Material [AlertDialog] elsewhere.
///
/// A [UpdateSeverity.required] check is blocking — no barrier dismiss, no
/// back-button pop, and the "Update" button opens the store without closing
/// the dialog. An optional check adds a "Not now" action and dismisses after
/// the store opens.
Future<void> showUpdateDialog(
  BuildContext context,
  UpdateCheck check,
  String storeUrl,
) {
  final blocking = check.isBlocking;
  final release = check.release;
  final version = release?.latestVersion ?? '';
  final notes = release?.notes;

  final lead = blocking
      ? 'This version of Zen Chef is out of date and no longer supported. '
          'Update to the latest version to continue.'
      : version.isNotEmpty
          ? 'Version $version is available.'
          : 'A new version of Zen Chef is available.';

  return showAdaptiveDialog<void>(
    context: context,
    barrierDismissible: !blocking,
    builder: (context) {
      return PopScope(
        canPop: !blocking,
        child: AlertDialog.adaptive(
          title: Text(blocking ? 'Update required' : 'Update available'),
          content: Text(notes == null ? lead : '$lead\n\n$notes'),
          actions: [
            if (!blocking)
              _adaptiveAction(
                context: context,
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Not now'),
              ),
            _adaptiveAction(
              context: context,
              isDefault: true,
              onPressed: () {
                _openStore(storeUrl);
                if (!blocking) Navigator.of(context).pop();
              },
              child: const Text('Update'),
            ),
          ],
        ),
      );
    },
  );
}

Widget _adaptiveAction({
  required BuildContext context,
  required VoidCallback onPressed,
  required Widget child,
  bool isDefault = false,
}) {
  switch (Theme.of(context).platform) {
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
      return CupertinoDialogAction(
        onPressed: onPressed,
        isDefaultAction: isDefault,
        child: child,
      );
    default:
      return TextButton(onPressed: onPressed, child: child);
  }
}

Future<void> _openStore(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Nothing useful to do from inside a modal dialog.
  }
}
