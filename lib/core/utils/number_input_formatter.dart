import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats numeric text fields with thousands separators while allowing decimals.
class NumberInput extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,##0.##');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text;
    if (newText == '.' || newText.endsWith('.')) return newValue;

    final rawText = newText.replaceAll(',', '');
    if (rawText.isEmpty) return newValue;

    final value = double.tryParse(rawText);
    if (value == null) return oldValue;

    var formatted = _formatter.format(value);
    if (rawText.contains('.') && !formatted.contains('.')) {
      formatted += '.';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
