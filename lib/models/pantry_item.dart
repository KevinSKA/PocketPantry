import 'package:intl/intl.dart';

/// One food item stored in the pantry.
class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.price,
    this.barcode,
  });

  /// Unique id, used to find the item again when editing or deleting it.
  final String id;

  final String name;

  /// Only the calendar date matters; the time is always midnight.
  final DateTime expiryDate;

  /// Price in the app currency (see AppRules); always >= 0.
  final double price;

  /// Optional barcode used for the product lookup.
  final String? barcode;

  static final DateFormat _storageDateFormat = DateFormat('yyyy-MM-dd');

  /// Converts the item to a JSON-friendly map for storage.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'expiryDate': _storageDateFormat.format(expiryDate),
    'price': price,
    'barcode': barcode,
  };

  /// Builds an item from a map created by [toJson].
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
    id: json['id'] as String,
    name: json['name'] as String,
    expiryDate: DateTime.parse(json['expiryDate'] as String),
    price: (json['price'] as num).toDouble(),
    barcode: json['barcode'] as String?,
  );
}
