import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Mobile equivalent of `exportToCSV` in src/lib/costEngine.ts. There's no
/// browser download API on mobile, so the standard native pattern is: write
/// the file to the app's temp directory, then hand it to the OS share sheet
/// (save to Files, AirDrop, email, Slack, etc).
/// Outcome of an export attempt, so callers only confirm ("exported to CSV" +
/// notification) when the user actually completed the save/share — not when
/// they backed out of the share sheet.
enum ExportOutcome {
  /// No rows to export.
  noData,

  /// The user picked a target (Save to Files, Mail, AirDrop, …). On Android
  /// the OS usually can't report which, so a completed share also lands here.
  completed,

  /// The user dismissed the share sheet without choosing anything.
  dismissed,
}

/// Writes [data] to a temp `.csv` and hands it to the OS share sheet.
///
/// [sharePositionOrigin] anchors the share popover — required by iPadOS and
/// some iOS builds of the share sheet, which throw a `PlatformException`
/// when it is a zero rect. Callers pass a rect in the coordinate space of
/// the current view (e.g. from `MediaQuery.size`).
Future<ExportOutcome> exportToCSV(
  List<Map<String, dynamic>> data,
  String filename, {
  Rect? sharePositionOrigin,
}) async {
  if (data.isEmpty) return ExportOutcome.noData;

  final headers = data.first.keys.toList();
  final buffer = StringBuffer();
  buffer.writeln(headers.map(_csvEncode).join(','));
  for (final row in data) {
    buffer.writeln(headers.map((h) => _csvEncode(row[h])).join(','));
  }

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename.csv');
  await file.writeAsString(buffer.toString());

  final result = await Share.shareXFiles(
    [XFile(file.path)],
    text: filename,
    sharePositionOrigin: sharePositionOrigin,
  );
  return result.status == ShareResultStatus.dismissed
      ? ExportOutcome.dismissed
      : ExportOutcome.completed;
}

String _csvEncode(dynamic value) {
  final s = (value ?? '').toString();
  if (s.contains(',') || s.contains('"') || s.contains('\n')) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}
