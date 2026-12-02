import 'expiry.dart';

const int maxNameLength = 40;

/// Name is required and at most [maxNameLength] characters.
String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Name is required';
  if (name.length > maxNameLength) {
    return 'Name must be at most $maxNameLength characters';
  }
  return null;
}

/// Price is required and must be a number >= 0.
String? validatePrice(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Price is required';
  final price = parsePrice(text);
  if (price == null) return 'Enter a valid number, e.g. 3.50';
  if (price < 0) return 'Price cannot be negative';
  return null;
}

/// Parses "3.5" or "3,5". Returns null when the text is not a finite number.
double? parsePrice(String text) {
  final price = double.tryParse(text.trim().replaceAll(',', '.'));
  if (price == null || !price.isFinite) return null;
  return price;
}

/// The expiry date is required and cannot be in the past when adding.
/// When editing, an item that has already expired may keep its date.
String? validateExpiryDate(
  DateTime? date, {
  required DateTime today,
  required bool isAdding,
}) {
  if (date == null) return 'Choose an expiry date';
  if (isAdding && daysLeft(date, today) < 0) {
    return 'Expiry date cannot be in the past';
  }
  return null;
}
