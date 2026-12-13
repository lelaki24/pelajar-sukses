import '../models/transaction_model.dart';

/// Ringkasan pemasukan & pengeluaran satu bulan.
class MonthlySummary {
  const MonthlySummary({this.income = 0, this.expense = 0});

  final double income;
  final double expense;

  double get net => income - expense;
}

/// Total pemasukan & pengeluaran pada satu bulan tertentu.
class MonthTotal {
  const MonthTotal({
    required this.month,
    this.income = 0,
    this.expense = 0,
  });

  final DateTime month;
  final double income;
  final double expense;
}

/// Kontrak penyimpanan transaksi. Implementasinya berbeda per platform:
/// `sqflite` di Android/mobile dan `shared_preferences` di web.
abstract class TransactionStore {
  Future<List<TransactionModel>> fetchAll({TransactionType? type});

  Future<TransactionModel> insert(TransactionModel transaction);

  Future<void> deleteById(int id);

  Future<void> deleteAll();

  Future<double> totalBalance();

  Future<MonthlySummary> summaryForMonth(DateTime month);

  Future<List<MonthTotal>> lastSixMonths({DateTime? reference});

  Future<double> expenseTotalForDay(
    DateTime day, {
    TransactionCategory? category,
  });
}
