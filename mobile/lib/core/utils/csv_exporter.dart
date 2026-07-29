import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Mobile equivalent of `exportToCSV` in src/lib/costEngine.ts. There's no
/// browser download API on mobile, so the standard native pattern is: write
/// the file to the app's temp directory, then hand it to the OS share sheet
/// (save to Files, AirDrop, email, Slack, etc).
Future<void> exportToCSV(List<Map<String, dynamic>> data, String filename) async {
  if (data.isEmpty) return;

  final headers = data.first.keys.toList();
  final buffer = StringBuffer();
  buffer.writeln(headers.map(_csvEncode).join(','));
  for (final row in data) {
    buffer.writeln(headers.map((h) => _csvEncode(row[h])).join(','));
  }

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename.csv');
  await file.writeAsString(buffer.toString());

  await Share.shareXFiles([XFile(file.path)], text: filename);
}

String _csvEncode(dynamic value) {
  final s = (value ?? '').toString();
  if (s.contains(',') || s.contains('"') || s.contains('\n')) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}
