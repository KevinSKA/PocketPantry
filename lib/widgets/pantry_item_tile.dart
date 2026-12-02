import 'package:flutter/material.dart';

import '../logic/expiry.dart';
import '../logic/formatting.dart';
import '../models/pantry_item.dart';
import 'status_badge.dart';

/// One row of the list: name, days text, price and the status label.
class PantryItemTile extends StatelessWidget {
  const PantryItemTile({
    super.key,
    required this.item,
    required this.today,
    required this.onTap,
  });

  final PantryItem item;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(item.expiryDate, today);
    return ListTile(
      title: Text(item.name),
      subtitle: Text('${daysText(days)} · ${formatPrice(item.price)}'),
      trailing: StatusBadge(status: statusFor(days)),
      onTap: onTap,
    );
  }
}
