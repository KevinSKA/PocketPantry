import 'package:flutter/material.dart';

import '../data/pantry_repository.dart';
import '../logic/sorting.dart';
import '../models/pantry_item.dart';
import '../services/barcode_lookup_service.dart';
import '../widgets/pantry_item_tile.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Home screen: all items, sorted by expiry date.
class PantryListScreen extends StatefulWidget {
  const PantryListScreen({
    super.key,
    required this.repository,
    required this.lookupService,
  });

  final PantryRepository repository;
  final BarcodeLookupService lookupService;

  @override
  State<PantryListScreen> createState() => _PantryListScreenState();
}

class _PantryListScreenState extends State<PantryListScreen> {
  List<PantryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await widget.repository.loadItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _openAddScreen() async {
    // The form returns the new item, or null if the user went back.
    final newItem = await Navigator.of(context).push<PantryItem>(
      MaterialPageRoute(
        builder: (_) => ItemFormScreen(lookupService: widget.lookupService),
      ),
    );
    if (newItem == null) return;
    await widget.repository.addItem(newItem);
    await _loadItems();
  }

  Future<void> _openDetailScreen(PantryItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          item: item,
          repository: widget.repository,
          lookupService: widget.lookupService,
        ),
      ),
    );
    // The item may have been edited or deleted: reload from storage.
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sortedItems = sortByExpiry(_items, today);

    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      body: _buildBody(sortedItems, today),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddScreen,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  Widget _buildBody(List<PantryItem> sortedItems, DateTime today) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sortedItems.isEmpty) {
      return const Center(child: Text('Your pantry is empty'));
    }
    return ListView.separated(
      // Extra bottom space so the last row is not hidden by the Add button.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: sortedItems.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = sortedItems[index];
        return PantryItemTile(
          item: item,
          today: today,
          onTap: () => _openDetailScreen(item),
        );
      },
    );
  }
}
