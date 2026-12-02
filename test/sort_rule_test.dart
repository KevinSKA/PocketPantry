import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/sorting.dart';
import 'package:pocket_pantry/models/pantry_item.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  PantryItem item(String name, int daysFromToday) => PantryItem(
    id: name,
    name: name,
    expiryDate: today.add(Duration(days: daysFromToday)),
    price: 1,
  );

  List<String> names(List<PantryItem> items) =>
      items.map((item) => item.name).toList();

  test('fewest days left first', () {
    final items = [item('Rice', 30), item('Milk', 2), item('Bread', -1)];

    expect(names(sortByExpiry(items, today)), ['Bread', 'Milk', 'Rice']);
  });

  test('tie-break: same days left are sorted A–Z by name', () {
    final items = [
      item('Yogurt', 3),
      item('Cheese', 3),
      item('Apples', 10),
      item('Milk', 3),
    ];

    expect(names(sortByExpiry(items, today)), [
      'Cheese',
      'Milk',
      'Yogurt',
      'Apples',
    ]);
  });

  test('tie-break ignores upper/lower case', () {
    final items = [item('banana', 1), item('Apple', 1), item('cherry', 1)];

    expect(names(sortByExpiry(items, today)), ['Apple', 'banana', 'cherry']);
  });

  test('does not change the original list', () {
    final items = [item('B', 5), item('A', 1)];

    sortByExpiry(items, today);

    expect(names(items), ['B', 'A']);
  });
}
