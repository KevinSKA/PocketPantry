import '../config/app_rules.dart';

/// Freshness of an item, with the label shown in the UI.
enum ItemStatus {
  expired('Expired'),
  soon('Soon'),
  ok('OK');

  const ItemStatus(this.label);

  final String label;
}

/// Returns [date] with the time removed (midnight, local time).
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Number of calendar days from [today] until [expiryDate].
///
/// Negative when the item has already expired. The time of day is ignored.
/// Both dates are converted to UTC so a daylight-saving change (a 23- or
/// 25-hour day) cannot shift the result by one.
int daysLeft(DateTime expiryDate, DateTime today) {
  final expiry = DateTime.utc(
    expiryDate.year,
    expiryDate.month,
    expiryDate.day,
  );
  final now = DateTime.utc(today.year, today.month, today.day);
  return expiry.difference(now).inDays;
}

/// Status rule: below 0 → Expired, 0 to [threshold] (both included) → Soon,
/// above [threshold] → OK.
ItemStatus statusFor(
  int daysLeft, {
  int threshold = AppRules.soonThresholdDays,
}) {
  if (daysLeft < 0) return ItemStatus.expired;
  if (daysLeft <= threshold) return ItemStatus.soon;
  return ItemStatus.ok;
}

/// Human-readable days text, e.g. "in 3 days", "today", "2 days ago".
String daysText(int daysLeft) {
  if (daysLeft == 0) return 'today';
  if (daysLeft == 1) return 'in 1 day';
  if (daysLeft > 1) return 'in $daysLeft days';
  if (daysLeft == -1) return '1 day ago';
  return '${-daysLeft} days ago';
}
