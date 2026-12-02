import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/formatting.dart';
import 'package:pocket_pantry/logic/validators.dart';

void main() {
  group('validateName', () {
    test('is required', () {
      expect(validateName(''), 'Name is required');
      expect(validateName('   '), 'Name is required');
      expect(validateName(null), 'Name is required');
    });

    test('accepts up to 40 characters', () {
      expect(validateName('Milk'), isNull);
      expect(validateName('a' * 40), isNull);
    });

    test('rejects more than 40 characters', () {
      expect(validateName('a' * 41), 'Name must be at most 40 characters');
    });
  });

  group('validatePrice', () {
    test('is required', () {
      expect(validatePrice(''), 'Price is required');
    });

    test('must be a number', () {
      expect(validatePrice('abc'), 'Enter a valid number, e.g. 3.50');
      expect(validatePrice('Infinity'), 'Enter a valid number, e.g. 3.50');
    });

    test('cannot be negative', () {
      expect(validatePrice('-1'), 'Price cannot be negative');
    });

    test('accepts 0 and decimals with a dot or a comma', () {
      expect(validatePrice('0'), isNull);
      expect(validatePrice('3.5'), isNull);
      expect(validatePrice('3,5'), isNull);
      expect(parsePrice('3,5'), 3.5);
    });
  });

  group('validateExpiryDate', () {
    final today = DateTime(2026, 12, 2);

    test('is required', () {
      expect(
        validateExpiryDate(null, today: today, isAdding: true),
        'Choose an expiry date',
      );
    });

    test('cannot be in the past when adding', () {
      expect(
        validateExpiryDate(DateTime(2026, 12, 1), today: today, isAdding: true),
        'Expiry date cannot be in the past',
      );
      expect(
        validateExpiryDate(DateTime(2026, 12, 2), today: today, isAdding: true),
        isNull,
      );
    });

    test('a past date is kept when editing', () {
      expect(
        validateExpiryDate(
          DateTime(2026, 11, 1),
          today: today,
          isAdding: false,
        ),
        isNull,
      );
    });
  });

  test('formatPrice shows two decimals and the currency', () {
    expect(formatPrice(3.5), '3.50 USD');
    expect(formatPrice(0), '0.00 USD');
    expect(formatPrice(12), '12.00 USD');
  });
}
