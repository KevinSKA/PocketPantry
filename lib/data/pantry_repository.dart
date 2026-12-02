import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pantry_item.dart';

/// Saves the pantry items on the phone with shared_preferences.
///
/// The whole list is stored as one JSON string, so items are still there
/// after the app is closed and opened again.
class PantryRepository {
  static const String _storageKey = 'pantry_items';

  /// Reads all saved items (an empty list the first time).
  Future<List<PantryItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_storageKey);
    if (json == null) return [];
    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((entry) => PantryItem.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> addItem(PantryItem item) async {
    final items = await loadItems();
    items.add(item);
    await _saveItems(items);
  }

  /// Replaces the saved item that has the same id as [item].
  Future<void> updateItem(PantryItem item) async {
    final items = await loadItems();
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) return;
    items[index] = item;
    await _saveItems(items);
  }

  Future<void> deleteItem(String id) async {
    final items = await loadItems();
    items.removeWhere((item) => item.id == id);
    await _saveItems(items);
  }

  Future<void> _saveItems(List<PantryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_storageKey, json);
  }
}
