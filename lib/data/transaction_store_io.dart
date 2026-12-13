import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/transaction_model.dart';
import '../utils/formatters.dart';
import 'transaction_store.dart';

/// Implementasi penyimpanan untuk Android/mobile memakai SQLite (sqflite).
class SqliteTransactionStore implements TransactionStore {
  static const String _dbName = 'pelajar_sukses.db';
  static const int _dbVersion = 1;
  static const String _table = 'transactions';

  Database? _database;
  Future<Database>? _opening;

  Future<Database> get _db async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }
    final opening = _opening;
    if (opening != null) {
      return opening;
    }
    final future = _openDatabase();
    _opening = future;
    try {
      final opened = await future;
      _database = opened;
      return opened;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _openDatabase() async {
    final path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            amount REAL NOT NULL,
            date TEXT NOT NULL,
            note TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_transactions_date ON $_table(date DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_transactions_type ON $_table(type)',
        );
      },
    );
  }

  @override
  Future<List<TransactionModel>> fetchAll({TransactionType? type}) async {
    final db = await _db;
    final rows = await db.query(
      _table,
      where: type == null ? null : 'type = ?',
      whereArgs: type == null ? null : [type.toDb()],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  @override
  Future<TransactionModel> insert(TransactionModel transaction) async {
    final db = await _db;
    final id = await db.insert(_table, transaction.toMap());
    return transaction.copyWith(id: id);
  }

  @override
  Future<void> deleteById(int id) async {
    final db = await _db;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> deleteAll() async {
    final db = await _db;
    await db.delete(_table);
  }

  @override
  Future<double> totalBalance() async {
    final db = await _db;
    final rows = await db.rawQuery(
      "SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) "
      'AS total FROM $_table',
    );
    if (rows.isEmpty) {
      return 0;
    }
    return (rows.first['total'] as num?)?.toDouble() ?? 0;
  }

  @override
  Future<MonthlySummary> summaryForMonth(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT type, SUM(amount) AS total FROM $_table '
      'WHERE date >= ? AND date < ? GROUP BY type',
      [dbDateFormat.format(start), dbDateFormat.format(end)],
    );
    var income = 0.0;
    var expense = 0.0;
    for (final row in rows) {
      final total = (row['total'] as num?)?.toDouble() ?? 0;
      if (row['type'] == 'income') {
        income = total;
      } else if (row['type'] == 'expense') {
        expense = total;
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
    final nextMonth = DateTime(now.year, now.month + 1, 1);

    final db = await _db;
    final rows = await db.rawQuery(
      "SELECT substr(date, 1, 7) AS month_key, type, SUM(amount) AS total "
      'FROM $_table WHERE date >= ? AND date < ? '
      'GROUP BY month_key, type',
      [dbDateFormat.format(months.first), dbDateFormat.format(nextMonth)],
    );

    final totals = <String, Map<String, double>>{};
    for (final row in rows) {
      final key = row['month_key'] as String?;
      if (key == null) {
        continue;
      }
      final entry = totals.putIfAbsent(key, () => <String, double>{});
      final total = (row['total'] as num?)?.toDouble() ?? 0;
      if (row['type'] == 'income') {
        entry['income'] = total;
      } else if (row['type'] == 'expense') {
        entry['expense'] = total;
      }
    }

    return months.map((month) {
      final key = '${month.year.toString().padLeft(4, '0')}-'
          '${month.month.toString().padLeft(2, '0')}';
      final entry = totals[key];
      return MonthTotal(
        month: month,
        income: entry?['income'] ?? 0,
        expense: entry?['expense'] ?? 0,
      );
    }).toList();
  }

  @override
  Future<double> expenseTotalForDay(
    DateTime day, {
    TransactionCategory? category,
  }) async {
    final start = startOfDay(day);
    final end = start.add(const Duration(days: 1));
    final db = await _db;
    final arguments = <Object?>[
      'expense',
      dbDateFormat.format(start),
      dbDateFormat.format(end),
      if (category != null) category.toDb(),
    ];
    final rows = await db.rawQuery(
      'SELECT SUM(amount) AS total FROM $_table '
      'WHERE type = ? AND date >= ? AND date < ?'
      '${category != null ? ' AND category = ?' : ''}',
      arguments,
    );
    if (rows.isEmpty) {
      return 0;
    }
    return (rows.first['total'] as num?)?.toDouble() ?? 0;
  }
}

/// Membuat store SQLite untuk platform Android/mobile.
TransactionStore createTransactionStore() => SqliteTransactionStore();
