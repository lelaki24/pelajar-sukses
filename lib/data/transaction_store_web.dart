import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction_model.dart';
import '../utils/app_assets.dart';
import '../utils/formatters.dart';
import 'transaction_store.dart';

/// Implementasi penyimpanan untuk Chrome/web memakai shared_preferences
/// (localStorage), sehingga tidak pernah memanggil sqflite di web.
class PrefsTransactionStore implements TransactionStore {
  Future<List<TransactionModel>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(PrefKeys.transactions);
    if (raw == null || raw.trim().isEmpty) {
      return <TransactionModel>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return <TransactionModel>[];
      }
      final items = <TransactionModel>[];
      for (final entry in decoded) {
        if (entry is Map) {
          items.add(TransactionModel.fromMap(Map<String, Object?>.from(entry)));
        }
      }
      return items;
    } catch (_) {
      return <TransactionModel>[];
    }
  }

  Future<void> _writeAll(List<TransactionModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(
      items.map((item) => item.toMap()).toList(),
    );
    await prefs.setString(PrefKeys.transactions, payload);
  }

  List<TransactionModel> _sorted(List<TransactionModel> items) {
    final copy = List<TransactionModel>.from(items);
    copy.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) {
        return byDate;
      }
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return copy;
  }

  int _nextId(List<TransactionModel> items) {
    var next = 1;
    for (final item in items) {
      final id = item.id ?? 0;
      if (id >= next) {
        next = id + 1;
      }
    }
    return next;
  }

  @override
  Future<List<TransactionModel>> fetchAll({TransactionType? type}) async {
    final items = await _readAll();
    final filtered = type == null
        ? items
        : items.where((item) => item.type == type).toList();
    return _sorted(filtered);
  }

  @override
  Future<TransactionModel> insert(TransactionModel transaction) async {
    final items = await _readAll();
    final saved = transaction.copyWith(id: _nextId(items));
    items.add(saved);
    await _writeAll(items);
    return saved;
  }

  @override
  Future<void> deleteById(int id) async {
    final items = await _readAll();
    items.removeWhere((item) => item.id == id);
    await _writeAll(items);
  }

  @override
  Future<void> deleteAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(PrefKeys.transactions);
  }

  @override
  Future<double> totalBalance() async {
    final items = await _readAll();
    var total = 0.0;
    for (final item in items) {
      total += item.type == TransactionType.income ? item.amount : -item.amount;
    }
    return total;
  }

  @override
  Future<MonthlySummary> summaryForMonth(DateTime month) async {
    final start = startOfMonth(month);
    final end = DateTime(month.year, month.month + 1, 1);
    final items = await _readAll();
    var income = 0.0;
    var expense = 0.0;
    for (final item in items) {
      if (item.date.isBefore(start) || !item.date.isBefore(end)) {
        continue;
      }
      if (item.type == TransactionType.income) {
        income += item.amount;
      } else {
        expense += item.amount;
      }
    }
    return MonthlySummary(income: income, expense: expense);
  }

  @override
  Future<List<MonthTotal>> lastSixMonths({DateTime? reference}) async {
    final now = reference ?? DateTime.now();
    final months = List<DateTime>.generate(
      6,
      (index) => DateTime(now.year, now.month - 5 + index, 1),
    );
    final items = await _readAll();

    return months.map((month) {
      final end = DateTime(month.year, month.month + 1, 1);
      var income = 0.0;
      var expense = 0.0;
      for (final item in items) {
        if (item.date.isBefore(month) || !item.date.isBefore(end)) {
          continue;
        }
        if (item.type == TransactionType.income) {
          income += item.amount;
        } else {
          expense += item.amount;
        }
      }
      return MonthTotal(month: month, income: income, expense: expense);
    }).toList();
  }

  @override
  Future<double> expenseTotalForDay(
    DateTime day, {
    TransactionCategory? category,
  }) async {
    final target = startOfDay(day);
    final items = await _readAll();
    var total = 0.0;
    for (final item in items) {
      if (item.type != TransactionType.expense) {
        continue;
      }
      if (!isSameDay(item.date, target)) {
        continue;
      }
      if (category != null && item.category != category) {
        continue;
      }
      total += item.amount;
    }
    return total;
  }
}

/// Membuat store shared_preferences untuk platform web.
TransactionStore createTransactionStore() => PrefsTransactionStore();
