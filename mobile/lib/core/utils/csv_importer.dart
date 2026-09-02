import 'dart:convert';

import 'package:file_picker/file_picker.dart';

/// Counterpart to [exportToCSV] in csv_exporter.dart. Opens the native file
/// picker, reads the chosen `.csv`, and returns its rows as a list of
/// header -> cell maps (one map per data row). Returns `null` if the user
/// cancels the picker.
Future<List<Map<String, String>>?> pickCsvRows() async {
  // NOTE: `FileType.custom` with `allowedExtensions: ['csv']` greys out CSV
  // files in the Android document picker (Android matches by MIME type, and
  // many `.csv` files report `application/octet-stream`). So we pick "any"
  // file and validate the extension ourselves.
  final result = await FilePicker.platform.pickFiles(withData: true);
  if (result == null || result.files.isEmpty) return null;

  final file = result.files.first;
  final ext = (file.extension ?? '').toLowerCase();
  if (ext != 'csv' && ext != 'txt') {
    throw const FormatException('Please choose a .csv file.');
  }

  final bytes = file.bytes;
  if (bytes == null) return <Map<String, String>>[];

  // Strip a UTF-8 BOM if a spreadsheet added one.
  var text = utf8.decode(bytes, allowMalformed: true);
  if (text.startsWith('﻿')) text = text.substring(1);

  return parseCsv(text);
}

/// Minimal RFC-4180 CSV parser: handles quoted fields, escaped `""` quotes,
/// and embedded newlines/commas. The first non-empty row is treated as the
/// header. Kept hand-rolled to match the hand-rolled encoder and avoid a
/// new dependency just for parsing.
List<Map<String, String>> parseCsv(String input) {
  final rows = <List<String>>[];
  var field = StringBuffer();
  var record = <String>[];
  var inQuotes = false;

  void endField() {
    record.add(field.toString());
    field = StringBuffer();
  }

  void endRecord() {
    endField();
    if (record.length != 1 || record.first.trim().isNotEmpty) {
      rows.add(record);
    }
    record = <String>[];
  }

  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < input.length && input[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(ch);
      }
    } else {
      switch (ch) {
        case '"':
          inQuotes = true;
        case ',':
          endField();
        case '\r':
          break;
        case '\n':
          endRecord();
        default:
          field.write(ch);
      }
    }
  }
  // Flush trailing field/record without a closing newline.
  if (field.isNotEmpty || record.isNotEmpty) endRecord();

  if (rows.isEmpty) return <Map<String, String>>[];

  final headers = rows.first.map((h) => h.trim()).toList();
  return rows.skip(1).map((r) {
    final map = <String, String>{};
    for (var c = 0; c < headers.length; c++) {
      map[headers[c]] = c < r.length ? r[c].trim() : '';
    }
    return map;
  }).toList();
}

/// Tolerant numeric parse for CSV cells: accepts `1,234.5`, `$3.00`, blanks.
double? parseCsvNum(String? raw) {
  if (raw == null) return null;
  final cleaned = raw.replaceAll(RegExp(r'[^0-9eE.\-]'), '');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}
