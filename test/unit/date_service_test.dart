import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/utils/date_service.dart';

void main() {
  group('DateService Tests', () {
    test('normalize removes time components', () {
      final dt = DateTime(2023, 12, 16, 15, 30, 45);
      final norm = DateService.normalize(dt);
      expect(norm.year, 2023);
      expect(norm.month, 12);
      expect(norm.day, 16);
      expect(norm.hour, 0);
      expect(norm.minute, 0);
      expect(norm.second, 0);
    });

    test('formatIsoDate and parseIsoDate roundtrip', () {
      final date = DateTime.utc(2023, 12, 3);
      final iso = DateService.formatIsoDate(date);
      expect(iso, '2023-12-03');

      final parsed = DateService.parseIsoDate(iso);
      expect(parsed, date);
    });

    test('daysBetween calculates exact calendar days difference', () {
      final from = DateTime(2023, 12, 3, 23, 59);
      final to = DateTime(2023, 12, 16, 0, 1);

      final days = DateService.daysBetween(from, to);
      expect(days, 13);
    });

    test('daysBetween handles same day', () {
      final from = DateTime(2023, 12, 16, 8, 0);
      final to = DateTime(2023, 12, 16, 22, 0);

      final days = DateService.daysBetween(from, to);
      expect(days, 0);
    });
  });
}
