import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/services/barcode_lookup_service.dart';

void main() {
  BarcodeLookupService serviceReturning(String body, int statusCode) =>
      BarcodeLookupService(
        client: MockClient((_) async => http.Response(body, statusCode)),
      );

  test('calls the Open Food Facts product URL', () async {
    Uri? requested;
    final service = BarcodeLookupService(
      client: MockClient((request) async {
        requested = request.url;
        return http.Response(
          '{"status":1,"product":{"product_name":"Nutella"}}',
          200,
        );
      }),
    );

    await service.lookup('3017624010701');

    expect(
      requested.toString(),
      'https://world.openfoodfacts.org/api/v2/product/3017624010701.json'
      '?fields=product_name',
    );
  });

  test('found: returns the product name', () async {
    final service = serviceReturning(
      '{"code":"3017624010701","product":{"product_name":"Nutella"},'
      '"status":1,"status_verbose":"product found"}',
      200,
    );

    final result = await service.lookup('3017624010701');

    expect(result.status, LookupStatus.found);
    expect(result.productName, 'Nutella');
  });

  test('status 0 with HTTP 404 is not found', () async {
    final service = serviceReturning(
      '{"code":"5999999999991","status":0,"status_verbose":"product not found"}',
      404,
    );

    final result = await service.lookup('5999999999991');

    expect(result.status, LookupStatus.notFound);
  });

  test('status 0 with HTTP 200 is not found', () async {
    final service = serviceReturning(
      '{"code":"0","status":0,"status_verbose":"no code or invalid code"}',
      200,
    );

    expect((await service.lookup('0')).status, LookupStatus.notFound);
  });

  test('a product without a name is not found', () async {
    final service = serviceReturning(
      '{"status":1,"product":{"product_name":""}}',
      200,
    );

    expect((await service.lookup('123')).status, LookupStatus.notFound);
  });

  test('no internet is a connection error', () async {
    final service = BarcodeLookupService(
      client: MockClient((_) async => throw const SocketException('offline')),
    );

    expect((await service.lookup('123')).status, LookupStatus.connectionError);
  });

  test('a server error is a connection error', () async {
    final service = serviceReturning('Service unavailable', 503);

    expect((await service.lookup('123')).status, LookupStatus.connectionError);
  });
}
