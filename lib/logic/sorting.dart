import '../models/pantry_item.dart';
import 'expiry.dart';

/// Sort rule "by expiry date": fewest days left first; items with the same
/// days left are in A–Z name order (ignoring upper/lower case).
///
/// Returns a new list and leaves [items] unchanged.
List<PantryItem> sortByExpiry(List<PantryItem> items, DateTime today) {
  final sorted = List<PantryItem>.of(items);
  sorted.sort((a, b) {
    final byDaysLeft = daysLeft(
      a.expiryDate,
      today,
    ).compareTo(daysLeft(b.expiryDate, today));
    if (byDaysLeft != 0) return byDaysLeft;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}
