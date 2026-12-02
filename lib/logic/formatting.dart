import 'package:intl/intl.dart';

import '../config/app_rules.dart';

/// Price with two decimals and the currency, e.g. "3.50 USD".
String formatPrice(double price) =>
    '${price.toStringAsFixed(2)} ${AppRules.currency}';

/// Date shown to the user, e.g. "Dec 2, 2026".
String formatDate(DateTime date) => DateFormat.yMMMd().format(date);
