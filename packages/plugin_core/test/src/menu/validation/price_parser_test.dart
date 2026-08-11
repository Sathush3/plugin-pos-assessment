import 'package:plugin_core/plugin_core.dart';
import 'package:test/test.dart';

void main() {
  group('tryParseCents', () {
    group('valid values', () {
      const validCases = <String, int>{
        '12': 1200,
        '12.5': 1250,
        '12.50': 1250,
        '0.99': 99,
        ' 12 ': 1200,
        ' 12.5 ': 1250,
        '0.01': 1,
        '9999': 999900,
        '0.10': 10,
      };

      for (final entry in validCases.entries) {
        final input = entry.key;
        final expected = entry.value;
        test('parses "$input" to $expected cents', () {
          expect(tryParseCents(input), expected);
        });
      }
    });

    group('invalid values', () {
      const invalidCases = <String>[
        '',
        '   ',
        '0',
        '0.00',
        '-1',
        '-1.50',
        'abc',
        '12.999',
        '12.5.0',
        '12,50',
        '12€',
        r'$12',
        r'$12.50',
        '1 2',
        '0.0',
        '.',
        '..',
        '12.',
        '7.',
        '12.5.0.1',
        '1,200',
      ];

      for (final input in invalidCases) {
        test('rejects "$input"', () {
          expect(tryParseCents(input), isNull);
        });
      }
    });

    test('parses a large value exactly', () {
      expect(tryParseCents('123456789.99'), 12345678999);
    });
  });
}
