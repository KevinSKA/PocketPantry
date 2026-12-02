import 'package:flutter/material.dart';

import '../data/pantry_repository.dart';
import '../logic/expiry.dart';
import '../logic/formatting.dart';
import '../models/pantry_item.dart';
import '../services/barcode_lookup_service.dart';
import '../widgets/status_badge.dart';
import 'item_form_screen.dart';

/// Shows all fields of one item, with Edit and Delete buttons.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.item,
    required this.repository,
    required this.lookupService,
  });

  final PantryItem item;
  final PantryRepository repository;
  final BarcodeLookupService lookupService;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  /// Current version of the item; replaced after an edit.
  late PantryItem _item = widget.item;

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<PantryItem>(
      MaterialPageRoute(
        builder: (_) =>
            ItemFormScreen(lookupService: widget.lookupService, item: _item),
      ),
    );
    if (updated == null) return;
    await widget.repository.updateItem(updated);
    if (!mounted) return;
    setState(() => _item = updated);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // Cancel, tapping outside or the back button all leave the item alone.
    if (confirmed != true) return;

    await widget.repository.deleteItem(_item.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(_item.expiryDate, DateTime.now());
    final status = statusFor(days);

    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailRow(label: 'Name', value: _item.name),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Status'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  StatusBadge(status: status),
                  const SizedBox(width: 8),
                  Text(daysText(days)),
                ],
              ),
            ),
          ),
          _DetailRow(label: 'Expiry date', value: formatDate(_item.expiryDate)),
          _DetailRow(label: 'Price', value: formatPrice(_item.price)),
          _DetailRow(label: 'Barcode', value: _item.barcode ?? 'None'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
