import 'package:flutter/services.dart';

/// Mengelompokkan digit dengan titik ribuan, contoh `250000` -> `250.000`.
String groupDigits(String digits) {
  if (digits.isEmpty) {
    return '';
  }
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    final remaining = digits.length - index;
    buffer.write(digits[index]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return buffer.toString();
}

/// Mengubah teks nominal (boleh mengandung titik) menjadi angka bulat.
int parseCurrencyText(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) {
    return 0;
  }
  return int.tryParse(digits) ?? 0;
}

/// Teks awal untuk kolom nominal, contoh `250000` -> `250.000`.
String formatCurrencyText(num value) =>
    groupDigits(value.round().abs().toString());

/// Formatter isian nominal Rupiah yang nyaman diketik (ribuan otomatis).
class CurrencyInputFormatter extends TextInputFormatter {
  const CurrencyInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    final grouped = groupDigits(digits);
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: grouped.length),
    );
  }
}
