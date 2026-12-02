import 'package:flutter_test/flutter_test.dart';

import 'package:pocket_pantry/main.dart';

void main() {
  testWidgets('App starts and shows the title', (tester) async {
    await tester.pumpWidget(const PocketPantryApp());

    expect(find.text('PocketPantry'), findsOneWidget);
  });
}
