import 'package:flutter_test/flutter_test.dart';
import 'package:costchef_mobile/core/utils/csv_importer.dart';

void main() {
  group('parseCsv', () {
    test('parses headers and rows', () {
      final rows = parseCsv('Name,Unit,Stock\nFlour,kg,10\nSalt,g,500\n');
      expect(rows, hasLength(2));
      expect(rows[0], {'Name': 'Flour', 'Unit': 'kg', 'Stock': '10'});
      expect(rows[1]['Stock'], '500');
    });

    test('handles quoted fields with commas, quotes and newlines', () {
      final rows = parseCsv('Name,Note\n"Smith, John","He said ""hi""\nagain"\n');
      expect(rows[0]['Name'], 'Smith, John');
      expect(rows[0]['Note'], 'He said "hi"\nagain');
    });

    test('skips blank lines and tolerates trailing row without newline', () {
      final rows = parseCsv('A,B\n\n1,2');
      expect(rows, hasLength(1));
      expect(rows[0], {'A': '1', 'B': '2'});
    });
  });

  group('parseCsvNum', () {
    test('strips currency and thousands separators', () {
      expect(parseCsvNum(r'$1,234.50'), 1234.50);
      expect(parseCsvNum('  '), isNull);
      expect(parseCsvNum('-3.5'), -3.5);
    });
  });
}
