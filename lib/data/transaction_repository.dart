import '../models/transaction_model.dart';
import 'transaction_store.dart';
import 'transaction_store_web.dart'
    if (dart.library.io) 'transaction_store_io.dart' as platform;

/// Akses tunggal ke penyimpanan transaksi. Di Android memakai sqflite,
/// di Chrome/web otomatis memakai shared_preferences.
class TransactionRepository {
  TransactionRepository._();

  static final TransactionRepository instance = TransactionRepository._();

  TransactionStore? _store;

  TransactionStore get _storeInstance =>
      _store ??= platform.createTransactionStore();

  Future<List<TransactionModel>> fetchAll({TransactionType? type}) =>
      _storeInstance.fetchAll(type: type);

  Future<TransactionModel> insert(TransactionModel transaction) =>
      _storeInstance.insert(transaction);

  Future<void> deleteById(int id) => _storeInstance.deleteById(id);

  Future<void> deleteAll() => _storeInstance.deleteAll();

  Future<double> totalBalance() => _storeInstance.totalBalance();

  Future<MonthlySummary> summaryForMonth(DateTime month) =>
      _storeInstance.summaryForMonth(month);

  Future<List<MonthTotal>> lastSixMonths({DateTime? reference}) =>
      _storeInstance.lastSixMonths(reference: reference);

  Future<double> expenseTotalForDay(
    DateTime day, {
    TransactionCategory? category,
  }) =>
      _storeInstance.expenseTotalForDay(day, category: category);
}
