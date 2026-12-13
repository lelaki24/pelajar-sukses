import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';

/// Kartu transaksi yang dipakai di Beranda dan Riwayat.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  final TransactionModel transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final accent = categoryColor(transaction.category);
    final note = transaction.note?.trim() ?? '';
    final subtitle = note.isEmpty
        ? dateShort.format(transaction.date)
        : '${dateShort.format(transaction.date)} · $note';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderSoft),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: categoryTint(transaction.category),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  categoryIcon(transaction.category),
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: inkGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatSignedRupiah(transaction.amount, isIncome: isIncome),
                style: numberTextStyle.copyWith(
                  fontSize: 14,
                  color: isIncome ? successGreen : errorRed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
