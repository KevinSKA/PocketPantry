import 'package:flutter/material.dart';

import 'data/pantry_repository.dart';
import 'screens/pantry_list_screen.dart';
import 'services/barcode_lookup_service.dart';

void main() {
  runApp(
    PocketPantryApp(
      repository: PantryRepository(),
      lookupService: BarcodeLookupService(),
    ),
  );
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({
    super.key,
    required this.repository,
    required this.lookupService,
  });

  /// Passed in (instead of created inside) so tests can use fakes.
  final PantryRepository repository;
  final BarcodeLookupService lookupService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: PantryListScreen(
        repository: repository,
        lookupService: lookupService,
      ),
    );
  }
}
