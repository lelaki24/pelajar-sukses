import '../utils/formatters.dart';

/// Jenis transaksi keuangan.
enum TransactionType {
  income,
  expense;

  String toDb() => name;

  String get label =>
      this == TransactionType.income ? 'Pemasukan' : 'Pengeluaran';

  static TransactionType fromDb(String value) =>
      value == 'income' ? TransactionType.income : TransactionType.expense;
}

extension TransactionTypeExtension on TransactionType {
  bool get isIncome => this == TransactionType.income;
}

/// Kategori transaksi yang relevan untuk pelajar.
enum TransactionCategory {
  uangSaku,
  beasiswa,
  jajan,
  transport,
  tugasBuku,
  nabung,
  lainnya;

  String toDb() {
    switch (this) {
      case TransactionCategory.uangSaku:
        return 'uang_saku';
      case TransactionCategory.beasiswa:
        return 'beasiswa';
      case TransactionCategory.jajan:
        return 'jajan';
      case TransactionCategory.transport:
        return 'transport';
      case TransactionCategory.tugasBuku:
        return 'tugas_buku';
      case TransactionCategory.nabung:
        return 'nabung';
      case TransactionCategory.lainnya:
        return 'lainnya';
    }
  }

  String get label {
    switch (this) {
      case TransactionCategory.uangSaku:
        return 'Uang Saku';
      case TransactionCategory.beasiswa:
        return 'Beasiswa/Bonus';
      case TransactionCategory.jajan:
        return 'Jajan';
      case TransactionCategory.transport:
        return 'Transport';
      case TransactionCategory.tugasBuku:
        return 'Tugas/Buku';
      case TransactionCategory.nabung:
        return 'Nabung';
      case TransactionCategory.lainnya:
        return 'Lainnya';
    }
  }

  static TransactionCategory fromDb(String value) {
    switch (value) {
      case 'uang_saku':
        return TransactionCategory.uangSaku;
      case 'beasiswa':
        return TransactionCategory.beasiswa;
      case 'jajan':
        return TransactionCategory.jajan;
      case 'transport':
        return TransactionCategory.transport;
      case 'tugas_buku':
        return TransactionCategory.tugasBuku;
      case 'nabung':
        return TransactionCategory.nabung;
      default:
        return TransactionCategory.lainnya;
    }
  }

  static List<TransactionCategory> forType(TransactionType type) {
    if (type == TransactionType.income) {
      return const [
        TransactionCategory.uangSaku,
        TransactionCategory.beasiswa,
        TransactionCategory.nabung,
        TransactionCategory.lainnya,
      ];
    }
    return const [
      TransactionCategory.jajan,
      TransactionCategory.transport,
      TransactionCategory.tugasBuku,
      TransactionCategory.lainnya,
    ];
  }
}

class TransactionModel {
  const TransactionModel({
    this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final TransactionType type;
  final TransactionCategory category;
  final double amount;
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type.toDb(),
      'category': category.toDb(),
      'amount': amount,
      'date': dbDateFormat.format(date),
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map['id'] as int?,
      type: TransactionType.fromDb(map['type'] as String? ?? 'expense'),
      category:
          TransactionCategory.fromDb(map['category'] as String? ?? 'lainnya'),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      note: map['note'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  TransactionModel copyWith({
    int? id,
    TransactionType? type,
    TransactionCategory? category,
    double? amount,
    DateTime? date,
    String? note,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
