/// Rules of this app, derived from the student ID 202400169.
///
/// A. Soon threshold: the last digit is 9 → 6 days.
/// B. Sort order: the second-to-last digit is 6 (even) → by expiry date.
/// C. Extra field: 2+0+2+4+0+0+1+6+9 = 24, 24 % 3 = 0 → price.
class AppRules {
  AppRules._();

  /// An item with 0 to [soonThresholdDays] days left (both included) is "Soon".
  static const int soonThresholdDays = 6;

  /// Currency shown after every price, e.g. "3.50 USD".
  static const String currency = 'USD';
}
