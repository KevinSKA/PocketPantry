import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/data/pantry_repository.dart';
import 'package:pocket_pantry/models/pantry_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final milk = PantryItem(
    id: '1',
    name: 'Milk',
    expiryDate: DateTime(2026, 12, 5),
    price: 1.25,
    barcode: '123',
  );

  setUp(() {
    // In-memory storage that starts empty for every test.
    SharedPreferences.setMockInitialValues({});
  });

  test('starts empty', () async {
    expect(await PantryRepository().loadItems(), isEmpty);
  });

  test('a saved item is read back by a new repository (app restart)', () async {
    await PantryRepository().addItem(milk);

    final items = await PantryRepository().loadItems();

    expect(items, hasLength(1));
    expect(items.first.id, '1');
    expect(items.first.name, 'Milk');
    expect(items.first.expiryDate, DateTime(2026, 12, 5));
    expect(items.first.price, 1.25);
    expect(items.first.barcode, '123');
  });

  test('updateItem replaces the item with the same id', () async {
    final repository = PantryRepository();
    await repository.addItem(milk);

    await repository.updateItem(
      PantryItem(
        id: '1',
        name: 'Oat milk',
        expiryDate: DateTime(2026, 12, 9),
        price: 2,
      ),
    );

    final items = await repository.loadItems();
    expect(items, hasLength(1));
    expect(items.first.name, 'Oat milk');
    expect(items.first.barcode, isNull);
  });

  test('deleteItem removes only that item', () async {
    final repository = PantryRepository();
    await repository.addItem(milk);
    await repository.addItem(
      PantryItem(
        id: '2',
        name: 'Eggs',
        expiryDate: DateTime(2026, 12, 10),
        price: 3,
      ),
    );

    await repository.deleteItem('1');

    final items = await repository.loadItems();
    expect(items.map((item) => item.name), ['Eggs']);
  });
}
