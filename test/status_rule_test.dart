import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/config/app_rules.dart';
import 'package:pocket_pantry/logic/expiry.dart';

void main() {
  const threshold = AppRules.soonThresholdDays; // 6

  test('the soon threshold is 6 days', () {
    expect(threshold, 6);
  });

  group('statusFor', () {
    test('-1 day left is Expired', () {
      expect(statusFor(-1), ItemStatus.expired);
    });

    test('0 days left (today) is Soon', () {
      expect(statusFor(0), ItemStatus.soon);
    });

    test('exactly the threshold (6) is Soon', () {
      expect(statusFor(threshold), ItemStatus.soon);
    });

    test('threshold + 1 (7) is OK', () {
      expect(statusFor(threshold + 1), ItemStatus.ok);
    });

    test('far in the past or future', () {
      expect(statusFor(-30), ItemStatus.expired);
      expect(statusFor(3), ItemStatus.soon);
      expect(statusFor(365), ItemStatus.ok);
    });
  });

  group('daysLeft', () {
    final today = DateTime(2026, 12, 2);

    test('counts calendar days', () {
      expect(daysLeft(DateTime(2026, 12, 1), today), -1);
      expect(daysLeft(DateTime(2026, 12, 2), today), 0);
      expect(daysLeft(DateTime(2026, 12, 8), today), 6);
      expect(daysLeft(DateTime(2026, 12, 9), today), 7);
    });

    test('ignores the time of day', () {
      final lateToday = DateTime(2026, 12, 2, 23, 59);
      expect(daysLeft(DateTime(2026, 12, 3), lateToday), 1);
      expect(daysLeft(DateTime(2026, 12, 2, 8), lateToday), 0);
    });

    test('works across months and years', () {
      expect(daysLeft(DateTime(2027, 1, 1), DateTime(2026, 12, 31)), 1);
      expect(daysLeft(DateTime(2026, 3, 1), DateTime(2026, 2, 28)), 1);
    });
  });

  test('daysText', () {
    expect(daysText(3), 'in 3 days');
    expect(daysText(1), 'in 1 day');
    expect(daysText(0), 'today');
    expect(daysText(-1), '1 day ago');
    expect(daysText(-2), '2 days ago');
  });
}
