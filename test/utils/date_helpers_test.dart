import 'package:flutter_test/flutter_test.dart';
import 'package:farma_home/utils/date_helpers.dart';

void main() {
  group('DateHelpers.formatTime', () {
    test('returns - for null', () {
      expect(DateHelpers.formatTime(null), '-');
    });

    test('returns - for empty', () {
      expect(DateHelpers.formatTime(''), '-');
    });

    test('formats valid time', () {
      final result = DateHelpers.formatTime('14:30');
      expect(result, contains('14'));
      expect(result, contains('30'));
    });

    test('returns raw string on invalid format', () {
      expect(DateHelpers.formatTime('invalid'), 'invalid');
    });
  });

  group('DateHelpers.formatDate', () {
    test('returns - for null', () {
      expect(DateHelpers.formatDate(null), '-');
    });

    test('returns - for empty', () {
      expect(DateHelpers.formatDate(''), '-');
    });

    test('formats ISO date to dd/MM/yyyy', () {
      expect(DateHelpers.formatDate('2025-01-15'), '15/01/2025');
    });

    test('returns raw string on invalid date', () {
      expect(DateHelpers.formatDate('not-a-date'), 'not-a-date');
    });
  });

  group('DateHelpers.formatDateTime', () {
    test('returns - for null', () {
      expect(DateHelpers.formatDateTime(null), '-');
    });

    test('returns - for empty', () {
      expect(DateHelpers.formatDateTime(''), '-');
    });

    test('formats ISO datetime', () {
      final result = DateHelpers.formatDateTime('2025-06-15T14:30:00');
      expect(result, '15/06/2025 14:30');
    });

    test('returns raw string on invalid', () {
      expect(DateHelpers.formatDateTime('bad'), 'bad');
    });
  });

  group('DateHelpers.isExpired', () {
    test('returns false for null', () {
      expect(DateHelpers.isExpired(null), false);
    });

    test('returns false for empty', () {
      expect(DateHelpers.isExpired(''), false);
    });

    test('returns true for past date', () {
      expect(DateHelpers.isExpired('2020-01-01'), true);
    });

    test('returns false for future date', () {
      expect(DateHelpers.isExpired('2099-12-31'), false);
    });

    test('returns false for invalid date', () {
      expect(DateHelpers.isExpired('invalid'), false);
    });
  });

  group('DateHelpers.isExpiringSoon', () {
    test('returns false for null', () {
      expect(DateHelpers.isExpiringSoon(null), false);
    });

    test('returns false for empty', () {
      expect(DateHelpers.isExpiringSoon(''), false);
    });

    test('returns false for past date', () {
      expect(DateHelpers.isExpiringSoon('2020-01-01'), false);
    });

    test('returns true for date within 30 days', () {
      final soon = DateTime.now().add(const Duration(days: 15));
      final dateStr = '${soon.year}-${soon.month.toString().padLeft(2, '0')}-${soon.day.toString().padLeft(2, '0')}';
      expect(DateHelpers.isExpiringSoon(dateStr), true);
    });

    test('returns false for date beyond 30 days', () {
      final far = DateTime.now().add(const Duration(days: 60));
      final dateStr = '${far.year}-${far.month.toString().padLeft(2, '0')}-${far.day.toString().padLeft(2, '0')}';
      expect(DateHelpers.isExpiringSoon(dateStr), false);
    });

    test('respects custom days parameter', () {
      final in10Days = DateTime.now().add(const Duration(days: 10));
      final dateStr = '${in10Days.year}-${in10Days.month.toString().padLeft(2, '0')}-${in10Days.day.toString().padLeft(2, '0')}';
      expect(DateHelpers.isExpiringSoon(dateStr, days: 7), false);
      expect(DateHelpers.isExpiringSoon(dateStr, days: 14), true);
    });

    test('returns false for invalid date', () {
      expect(DateHelpers.isExpiringSoon('bad'), false);
    });
  });

  group('DateHelpers.timeUntil', () {
    test('returns - for null', () {
      expect(DateHelpers.timeUntil(null), '-');
    });

    test('returns - for empty', () {
      expect(DateHelpers.timeUntil(''), '-');
    });

    test('returns - for invalid format', () {
      expect(DateHelpers.timeUntil('bad'), '-');
    });

    test('returns a time string for valid future time', () {
      final now = DateTime.now();
      final futureHour = (now.hour + 2) % 24;
      final result = DateHelpers.timeUntil('${futureHour.toString().padLeft(2, '0')}:00');
      expect(result, startsWith('en '));
    });
  });
}
