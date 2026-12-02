import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logic/expiry.dart';
import '../logic/formatting.dart';
import '../logic/validators.dart';
import '../models/pantry_item.dart';
import '../services/barcode_lookup_service.dart';

/// Add / Edit form. Pops with the new or updated [PantryItem] when the form
/// is valid; nothing is returned (or saved) while a field is invalid.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, required this.lookupService, this.item});

  final BarcodeLookupService lookupService;

  /// The item to edit, or null when adding a new one.
  final PantryItem? item;

  bool get isEditing => item != null;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _barcodeController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;

  DateTime? _expiryDate;

  /// True while waiting for the barcode web service.
  bool _lookingUp = false;

  /// "Product not found" / "No connection, try again", shown under the
  /// barcode field.
  String? _lookupMessage;

  /// Errors are only shown after the first Save attempt, then live.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _barcodeController = TextEditingController(text: item?.barcode ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item?.price.toStringAsFixed(2) ?? '',
    );
    _expiryDate = item?.expiryDate;
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _lookUpBarcode() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _lookupMessage = 'Enter a barcode first');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _lookingUp = true;
      _lookupMessage = null;
    });

    final result = await widget.lookupService.lookup(barcode);
    if (!mounted) return;

    setState(() {
      _lookingUp = false;
      switch (result.status) {
        case LookupStatus.found:
          _nameController.text = result.productName!;
        case LookupStatus.notFound:
          _lookupMessage = 'Product not found';
        case LookupStatus.connectionError:
          _lookupMessage = 'No connection, try again';
      }
    });
  }

  Future<void> _pickExpiryDate(FormFieldState<DateTime> field) async {
    final today = dateOnly(DateTime.now());
    final current = _expiryDate;
    // When adding, past dates cannot be chosen. When editing an item that
    // already expired, its own date stays selectable.
    final firstDate =
        (widget.isEditing && current != null && current.isBefore(today))
        ? current
        : today;
    final initialDate = (current == null || current.isBefore(firstDate))
        ? firstDate
        : current;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 10),
    );
    if (picked == null) return;
    setState(() => _expiryDate = picked);
    field.didChange(picked);
  }

  void _save() {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    final barcode = _barcodeController.text.trim();
    final item = PantryItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: dateOnly(_expiryDate!),
      price: parsePrice(_priceController.text)!,
      barcode: barcode.isEmpty ? null : barcode,
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildBarcodeRow(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              // Show the 40-character counter but let the validator explain
              // the error instead of silently blocking typing.
              maxLength: maxNameLength,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              validator: validateName,
            ),
            const SizedBox(height: 8),
            _buildExpiryDateField(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price',
                suffixText: 'USD',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: validatePrice,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            controller: _barcodeController,
            decoration: InputDecoration(
              labelText: 'Barcode (optional)',
              border: const OutlineInputBorder(),
              errorText: _lookupMessage,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) {
              if (_lookupMessage != null) {
                setState(() => _lookupMessage = null);
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 56,
          child: FilledButton.tonal(
            // null disables the button while the request is running.
            onPressed: _lookingUp ? null : _lookUpBarcode,
            child: _lookingUp
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Look up'),
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryDateField() {
    return FormField<DateTime>(
      initialValue: _expiryDate,
      validator: (date) => validateExpiryDate(
        date,
        today: DateTime.now(),
        isAdding: !widget.isEditing,
      ),
      builder: (field) {
        return InkWell(
          onTap: () => _pickExpiryDate(field),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Expiry date',
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.calendar_today),
              errorText: field.errorText,
            ),
            child: Text(
              field.value == null ? 'Choose a date' : formatDate(field.value!),
            ),
          ),
        );
      },
    );
  }
}
