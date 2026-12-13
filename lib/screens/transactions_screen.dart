import 'package:flutter/material.dart';

import '../data/transaction_repository.dart';
import '../models/transaction_model.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_center.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, this.onChanged});

  final Future<void> Function()? onChanged;

  @override
  TransactionsScreenState createState() => TransactionsScreenState();
}

class TransactionsScreenState extends State<TransactionsScreen> {
  List<TransactionModel> _all = const <TransactionModel>[];
  TransactionType? _filter;
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final items = await TransactionRepository.instance.fetchAll();
      if (!mounted) {
        return;
      }
      setState(() {
        _all = items;
        _loading = false;
        _hasError = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  List<TransactionModel> get _visible {
    if (_filter == null) {
      return _all;
    }
    return _all.where((item) => item.type == _filter).toList(growable: false);
  }

  List<TransactionModel> _visibleOf(TransactionType type) =>
      _all.where((item) => item.type == type).toList(growable: false);

  double _totalOf(TransactionType type) =>
      _visibleOf(type).fold(0, (sum, item) => sum + item.amount);

  void _applyFilter(TransactionType? filter) {
    if (_filter == filter) {
      return;
    }
    setState(() => _filter = filter);
  }

  Future<bool> _confirmDelete(TransactionModel transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus transaksi ini?'),
        content: Text(
          '${transaction.category.label} · ${formatRupiah(transaction.amount)}'
          '\n${dateShort.format(transaction.date)}'
          '\n\nTransaksi yang dihapus tidak bisa dikembalikan.',
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: errorRed),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteTransaction(TransactionModel transaction) async {
    final id = transaction.id;
    if (id == null) {
      return;
    }
    setState(() {
      _all = _all.where((item) => item.id != id).toList(growable: false);
    });
    try {
      await TransactionRepository.instance.deleteById(id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi dihapus')),
      );
      await widget.onChanged?.call();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus. Coba lagi ya.')),
      );
      await refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: 'Riwayat Transaksi',
            subtitle: '${_all.length} transaksi tersimpan offline',
            icon: Icons.receipt_long,
            showBack: false,
            trailing: IconButton(
              tooltip: 'Muat ulang',
              onPressed: refresh,
              icon: const Icon(Icons.refresh, color: inkGreen),
            ),
          ),
          _buildFilterRow(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    final incomeCount = _visibleOf(TransactionType.income).length;
    final expenseCount = _visibleOf(TransactionType.expense).length;
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              _FilterChip(
                label: 'Semua (${_all.length})',
                selected: _filter == null,
                onTap: () => _applyFilter(null),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Pemasukan ($incomeCount)',
                selected: _filter == TransactionType.income,
                onTap: () => _applyFilter(TransactionType.income),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Pengeluaran ($expenseCount)',
                selected: _filter == TransactionType.expense,
                onTap: () => _applyFilter(TransactionType.expense),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderSoft),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildMiniTotal(
                    label: 'Masuk',
                    amount: _totalOf(TransactionType.income),
                    color: successGreen,
                  ),
                ),
                Container(width: 1, height: 30, color: borderSoft),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMiniTotal(
                    label: 'Keluar',
                    amount: _totalOf(TransactionType.expense),
                    color: errorRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniTotal({
    required String label,
    required double amount,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10.5, color: textMuted),
            ),
            Text(
              formatRupiah(amount),
              style: numberTextStyle.copyWith(fontSize: 12.5, color: color),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return EmptyState(
        icon: Icons.cloud_off,
        title: 'Riwayat belum bisa dimuat',
        message:
            'Datamu tetap aman di perangkat. Coba muat ulang sebentar ya.',
        actionLabel: 'Muat Ulang',
        actionIcon: Icons.refresh,
        onAction: refresh,
      );
    }
    if (_visible.isEmpty) {
      return _buildEmpty();
    }
    return ResponsiveCenter(child: _buildList());
  }

  Widget _buildEmpty() {
    final String title;
    final String message;
    final IconData icon;
    switch (_filter) {
      case TransactionType.income:
        title = 'Belum ada pemasukan';
        message = 'Catat uang saku, beasiswa, atau pemasukan pertamamu.';
        icon = Icons.savings;
      case TransactionType.expense:
        title = 'Belum ada pengeluaran';
        message = 'Semua pengeluaran yang kamu catat akan muncul di sini.';
        icon = Icons.icecream;
      case null:
        title = 'Riwayat masih kosong';
        message =
            'Yuk, catat pemasukan atau pengeluaran pertamamu lewat tombol +.';
        icon = Icons.receipt_long;
    }
    return EmptyState(icon: icon, title: title, message: message);
  }

  Widget _buildDateHeader(DateTime date) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
      child: Row(
        children: [
          Text(
            dateGroupLabel(date),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: brandDeep,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: borderSoft)),
        ],
      ),
    );
  }

  Widget _buildList() {
    final entries = <Object>[];
    DateTime? lastDay;
    for (final transaction in _visible) {
      final day = startOfDay(transaction.date);
      if (lastDay == null || !isSameDay(lastDay, day)) {
        lastDay = day;
        entries.add(day);
      }
      entries.add(transaction);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        if (entry is DateTime) {
          return _buildDateHeader(entry);
        }
        final transaction = entry as TransactionModel;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Dismissible(
            key: ValueKey<int>(transaction.id ?? transaction.hashCode),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 22),
              decoration: BoxDecoration(
                color: errorRed,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.white),
            ),
            confirmDismiss: (_) => _confirmDelete(transaction),
            onDismissed: (_) => _deleteTransaction(transaction),
            child: TransactionTile(
              transaction: transaction,
              onTap: () => _showDetail(transaction),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDetail(TransactionModel transaction) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: borderSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: categoryTint(transaction.category),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    categoryIcon(transaction.category),
                    color: categoryColor(transaction.category),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.category.label,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: inkGreen,
                        ),
                      ),
                      Text(
                        transaction.type.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              formatRupiah(transaction.amount),
              style: numberTextStyle.copyWith(
                fontSize: 28,
                color: transaction.type == TransactionType.income
                    ? successGreen
                    : errorRed,
              ),
            ),
            const SizedBox(height: 12),
            _DetailLine(
              icon: Icons.calendar_today,
              label: dateFull.format(transaction.date),
            ),
            _DetailLine(
              icon: Icons.schedule,
              label: 'Dicatat ${dateShort.format(transaction.createdAt)}',
            ),
            if ((transaction.note ?? '').trim().isNotEmpty)
              _DetailLine(
                icon: Icons.notes,
                label: transaction.note!.trim(),
              ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(sheetContext, 'delete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: errorRed,
                side: const BorderSide(color: errorRed),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus Transaksi'),
            ),
          ],
        ),
      ),
    );

    if (action != 'delete' || !mounted) {
      return;
    }
    final confirmed = await _confirmDelete(transaction);
    if (!confirmed || !mounted) {
      return;
    }
    await _deleteTransaction(transaction);
  }

}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: brandDeep,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : textMuted,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: selected ? brandDeep : borderSoft),
      ),
      onSelected: (_) => onTap(),
    );
  }
}
class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

