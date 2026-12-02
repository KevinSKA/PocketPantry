import 'dart:convert';

import 'package:http/http.dart' as http;

/// Outcome of a barcode lookup.
enum LookupStatus { found, notFound, connectionError }

class LookupResult {
  const LookupResult(this.status, [this.productName]);

  final LookupStatus status;

  /// The product name; only set when [status] is [LookupStatus.found].
  final String? productName;
}

/// Looks up a product name on Open Food Facts from its barcode.
class BarcodeLookupService {
  /// [client] can be replaced by a fake client in tests.
  BarcodeLookupService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 10);

  Future<LookupResult> lookup(String barcode) async {
    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': 'product_name'},
    );

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'User-Agent': 'PocketPantry/1.0 (Flutter)'})
          .timeout(_timeout);
    } on Exception {
      // No internet, DNS failure, timeout...
      return const LookupResult(LookupStatus.connectionError);
    }

    // Open Food Facts answers 200 or 404 with a JSON body that has a "status"
    // field. Any other HTTP code means the request failed.
    if (response.statusCode != 200 && response.statusCode != 404) {
      return const LookupResult(LookupStatus.connectionError);
    }

    final Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      return const LookupResult(LookupStatus.connectionError);
    }
    if (body is! Map<String, dynamic>) {
      return const LookupResult(LookupStatus.connectionError);
    }

    // status 0 or a missing/empty name → not found.
    final product = body['product'];
    final name = product is Map<String, dynamic>
        ? product['product_name']
        : null;
    if (body['status'] == 1 && name is String && name.trim().isNotEmpty) {
      return LookupResult(LookupStatus.found, name.trim());
    }
    return const LookupResult(LookupStatus.notFound);
  }
}
