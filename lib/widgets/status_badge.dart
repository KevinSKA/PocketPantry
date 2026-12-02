import 'package:flutter/material.dart';

import '../logic/expiry.dart';

/// Colored label: Expired in red, Soon in orange, OK in green.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final ItemStatus status;

  static Color colorFor(ItemStatus status) => switch (status) {
    ItemStatus.expired => Colors.red.shade700,
    ItemStatus.soon => Colors.orange.shade800,
    ItemStatus.ok => Colors.green.shade700,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorFor(status),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
