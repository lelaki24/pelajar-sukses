import 'package:intl/intl.dart';

/// Format mata uang Rupiah tanpa desimal, contoh: `Rp 25.000`.
final NumberFormat currencyFormat = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// Format tanggal lengkap Bahasa Indonesia, contoh: `Senin, 05 November 2025`.
final DateFormat dateFull = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');

/// Format tanggal ringkas Bahasa Indonesia, contoh: `05 Nov 2025`.
final DateFormat dateShort = DateFormat('dd MMM yyyy', 'id_ID');

/// Format nama bulan ringkas, contoh: `Nov 2025`.
final DateFormat monthYearFormat = DateFormat('MMM yyyy', 'id_ID');

/// Format nama bulan saja, contoh: `Nov`.
final DateFormat monthShortFormat = DateFormat('MMM', 'id_ID');

/// Format tanggal untuk penyimpanan SQLite (`yyyy-MM-dd`).
final DateFormat dbDateFormat = DateFormat('yyyy-MM-dd');

/// Mengubah angka menjadi teks Rupiah, contoh: `formatRupiah(25000)`.
String formatRupiah(num value) => currencyFormat.format(value);

/// Label bulan dan tahun, contoh: `monthLabel(DateTime(2025, 11))` -> `Nov 2025`.
String monthLabel(DateTime date) => monthYearFormat.format(date);

/// Label angka ringkas untuk sumbu grafik, contoh: `1500000` -> `1,5jt`.
String compactRupiah(num value) {
  final absolute = value.abs();
  if (absolute >= 1000000) {
    final result = value / 1000000;
    return '${_shortDecimal(result)}jt';
  }
  if (absolute >= 1000) {
    final result = value / 1000;
    return '${_shortDecimal(result)}rb';
  }
  return value.toStringAsFixed(0);
}

String _shortDecimal(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// Nominal bertanda, contoh: `+ Rp 25.000` atau `− Rp 25.000`.
String formatSignedRupiah(num value, {required bool isIncome}) =>
    '${isIncome ? '+' : '−'} ${formatRupiah(value)}';

/// Persentase ramah dibaca, contoh: `20%` atau `12,5%`.
String formatPercent(num value, {int decimals = 1}) {
  final rounded = double.parse(value.toStringAsFixed(decimals));
  final text = rounded == rounded.roundToDouble()
      ? rounded.toStringAsFixed(0)
      : rounded.toStringAsFixed(decimals).replaceAll('.', ',');
  return '$text%';
}

/// Awal hari (jam 00:00) dari sebuah tanggal.
DateTime startOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// Awal bulan (tanggal 1, jam 00:00) dari sebuah tanggal.
DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month);

/// Apakah dua tanggal jatuh pada hari yang sama?
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Label grup tanggal riwayat: `Hari ini`, `Kemarin`, atau tanggal lengkap.
String dateGroupLabel(DateTime date) {
  final today = startOfDay(DateTime.now());
  final target = startOfDay(date);
  if (isSameDay(target, today)) {
    return 'Hari ini';
  }
  if (isSameDay(target, today.subtract(const Duration(days: 1)))) {
    return 'Kemarin';
  }
  return dateFull.format(target);
}
