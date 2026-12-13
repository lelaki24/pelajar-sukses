import 'package:flutter/material.dart';

/// Jenis isian pada kalkulator.
enum CalcFieldKind { money, integer, decimal, choice }

/// Pilihan pada isian bertipe `choice`.
class CalcChoice {
  const CalcChoice(this.value, this.label);

  final String value;
  final String label;
}

/// Definisi satu kolom isian kalkulator.
class CalcField {
  const CalcField({
    required this.key,
    required this.label,
    this.kind = CalcFieldKind.money,
    this.hint,
    this.helper,
    this.initialValue = 0,
    this.initialChoice,
    this.choices = const <CalcChoice>[],
    this.optional = false,
  });

  final String key;
  final String label;
  final CalcFieldKind kind;
  final String? hint;
  final String? helper;
  final num initialValue;
  final String? initialChoice;
  final List<CalcChoice> choices;
  final bool optional;

  bool get isChoice => kind == CalcFieldKind.choice;
}

/// Nilai isian yang sudah diparse, siap dipakai rumus.
class CalcInputs {
  const CalcInputs(this.values);

  final Map<String, dynamic> values;

  double money(String key) => _toNum(key)?.toDouble() ?? 0;

  int integer(String key) => _toNum(key)?.round() ?? 0;

  double decimal(String key) => _toNum(key)?.toDouble() ?? 0;

  num? _toNum(String key) {
    final value = values[key];
    if (value is num) {
      return value;
    }
    if (value is String) {
      return num.tryParse(value.replaceAll(',', '.'));
    }
    return null;
  }

  String choice(String key) => (values[key] as String?) ?? '';
}

/// Satu baris hasil perhitungan.
class CalcRow {
  const CalcRow.money({
    required this.label,
    required this.amount,
    this.color,
    this.caption,
  }) : text = null;

  const CalcRow.text({
    required this.label,
    required this.text,
    this.color,
    this.caption,
  }) : amount = null;

  final String label;
  final num? amount;
  final String? text;
  final Color? color;
  final String? caption;
}

/// Potongan diagram donat pada hasil perhitungan.
class CalcSlice {
  const CalcSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

/// Hasil akhir sebuah kalkulator.
class CalcResult {
  const CalcResult({
    this.headlineLabel,
    required this.headlineValue,
    this.headlineCaption,
    this.rows = const <CalcRow>[],
    this.slices = const <CalcSlice>[],
    this.tips = const <String>[],
    this.savableDailyLimit,
  });

  final String? headlineLabel;
  final String headlineValue;
  final String? headlineCaption;
  final List<CalcRow> rows;
  final List<CalcSlice> slices;
  final List<String> tips;
  final double? savableDailyLimit;
}

/// Kategori katalog rumus keuangan.
enum CalculatorCategory {
  uangSaku('Uang Saku', Icons.wallet),
  tabungan('Tabungan', Icons.savings),
  jajan('Jajan Harian', Icons.icecream),
  usaha('Usaha Pelajar', Icons.storefront),
  anggaran('Anggaran Sekolah', Icons.menu_book);

  const CalculatorCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Satu kalkulator lengkap: metadata, isian, dan fungsi hitungnya.
class CalculatorDefinition {
  const CalculatorDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    required this.fields,
    required this.compute,
    this.initialValues,
    this.tips = const <String>[],
  });

  final String id;
  final String title;
  final String description;
  final CalculatorCategory category;
  final IconData icon;
  final Color color;
  final List<CalcField> fields;
  final CalcResult Function(CalcInputs inputs) compute;
  final Future<Map<String, dynamic>> Function()? initialValues;
  final List<String> tips;

  String get searchText =>
      '$title $description ${category.label}'.toLowerCase();

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    return normalized.isEmpty || searchText.contains(normalized);
  }
}
