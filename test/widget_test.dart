import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/intl.dart';
import 'package:pocket_pantry/data/pantry_repository.dart';
import 'package:pocket_pantry/main.dart';
import 'package:pocket_pantry/services/barcode_lookup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stored JSON for an item expiring [days] days from today.
Map<String, dynamic> storedItem(
  String id,
  String name,
  int days,
  double price,
) {
  final now = DateTime.now();
  final expiry = DateTime(now.year, now.month, now.day + days);
  return {
    'id': id,
    'name': name,
    'expiryDate': DateFormat('yyyy-MM-dd').format(expiry),
    'price': price,
    'barcode': null,
  };
}

Future<void> pumpApp(
  WidgetTester tester, {
  List<Map<String, dynamic>> items = const [],
  MockClient? client,
}) async {
  SharedPreferences.setMockInitialValues({
    if (items.isNotEmpty) 'pantry_items': jsonEncode(items),
  });
  await tester.pumpWidget(
    PocketPantryApp(
      repository: PantryRepository(),
      lookupService: BarcodeLookupService(
        client: client ?? MockClient((_) async => http.Response('{}', 500)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty pantry shows the empty message and count 0', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('list is sorted by expiry and shows the three statuses', (
    tester,
  ) async {
    await pumpApp(
      tester,
      items: [
        storedItem('1', 'Rice', 30, 2),
        storedItem('2', 'Yogurt', 3, 1.5),
        storedItem('3', 'Bread', -2, 0.75),
        storedItem('4', 'Cheese', 3, 4),
      ],
    );

    expect(find.text('PocketPantry (4)'), findsOneWidget);

    final names = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((tile) => (tile.title as Text).data)
        .toList();
    expect(names, ['Bread', 'Cheese', 'Yogurt', 'Rice']);

    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Soon'), findsNWidgets(2));
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('2 days ago · 0.75 USD'), findsOneWidget);
    expect(find.text('in 3 days · 4.00 USD'), findsOneWidget);
  });

  testWidgets('saving an empty form shows an error next to each field', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Choose an expiry date'), findsOneWidget);
    expect(find.text('Price is required'), findsOneWidget);
    // Still on the form: nothing was saved.
    expect(find.text('Add item'), findsOneWidget);
  });

  testWidgets('barcode lookup fills the name when found', (tester) async {
    await pumpApp(
      tester,
      client: MockClient(
        (_) async => http.Response(
          '{"status":1,"product":{"product_name":"Nutella"}}',
          200,
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Barcode (optional)'),
      '3017624010701',
    );
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'Nutella'), findsOneWidget);
  });

  testWidgets('barcode lookup shows Product not found', (tester) async {
    await pumpApp(
      tester,
      client: MockClient((_) async => http.Response('{"status":0}', 404)),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Barcode (optional)'),
      '5999999999991',
    );
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();

    expect(find.text('Product not found'), findsOneWidget);
  });

  testWidgets('delete asks first; only Delete removes the item', (
    tester,
  ) async {
    await pumpApp(tester, items: [storedItem('1', 'Milk', 2, 1)]);

    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Milk?'), findsOneWidget);

    // Cancel keeps the item.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);

    // Delete removes it and goes back to the list.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });
}
