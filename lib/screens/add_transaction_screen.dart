import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/transaction_repository.dart';
import '../models/transaction_model.dart';
import '../utils/currency_input_formatter.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_center.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  static const List<int> _quickAmounts = [5000, 10000, 20000, 50000, 100000];

  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.jajan;
  DateTime _selectedDate = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _changeType(TransactionType type) {
    if (_type == type) {
      return;
    }
    setState(() {
      _type = type;
      _category = TransactionCategory.forType(type).first;
    });
  }

  void _applyQuickAmount(int amount) {
    _amountController.text = formatCurrencyText(amount);
    _amountController.selection = TextSelection.collapsed(
      offset: _amountController.text.length,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 3),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final amount = parseCurrencyText(_amountController.text).toDouble();
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal harus lebih besar dari 0 ya')),
      );
      return;
    }

    setState(() => _saving = true);
    final note = _noteController.text.trim();
    final transaction = TransactionModel(
      type: _type,
      category: _category,
      amount: amount,
      date: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      ),
      note: note.isEmpty ? null : note,
      createdAt: DateTime.now(),
    );

    try {
      await TransactionRepository.instance.insert(transaction);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil disimpan ✓')),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi belum tersimpan. Coba lagi ya.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const PageHeader(
            title: 'Catat Transaksi',
            subtitle: 'Satu langkah kecil, dompet jadi lebih sehat',
            icon: Icons.edit_note,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
              child: ResponsiveCenter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTypeCard(),
                      const SizedBox(height: 14),
                      _buildAmountCard(),
                      const SizedBox(height: 14),
                      _buildCategoryCard(),
                      const SizedBox(height: 14),
                      _buildDateCard(),
                      const SizedBox(height: 14),
                      _buildNoteField(),
                      const SizedBox(height: 8),
                      GradientButton(
                        label: _saving ? 'Menyimpan...' : 'Simpan Transaksi',
                        icon: Icons.check,
                        loading: _saving,
                        onPressed: _saving ? null : _save,
                      ),
                      const SizedBox(height: 14),
                      _buildOfflineNote(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jenis transaksi',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: inkGreen,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _TypeOption(
                    label: 'Pengeluaran',
                    icon: Icons.arrow_downward,
                    color: errorRed,
                    selected: _type == TransactionType.expense,
                    onTap: () => _changeType(TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeOption(
                    label: 'Pemasukan',
                    icon: Icons.arrow_upward,
                    color: successGreen,
                    selected: _type == TransactionType.income,
                    onTap: () => _changeType(TransactionType.income),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard() {
    final accent = _type == TransactionType.income ? successGreen : errorRed;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: const <TextInputFormatter>[
                CurrencyInputFormatter(),
              ],
              style: numberTextStyle.copyWith(fontSize: 26, color: accent),
              decoration: const InputDecoration(
                labelText: 'Nominal',
                hintText: '0',
                prefixText: 'Rp ',
                helperText: 'Titik ribuan otomatis, tinggal ketik angkanya',
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) {
                  return 'Nominal belum diisi';
                }
                if (parseCurrencyText(text) <= 0) {
                  return 'Nominal harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final amount in _quickAmounts)
                  ActionChip(
                    label: Text('+${amount ~/ 1000}rb'),
                    onPressed: () => _applyQuickAmount(amount),
                    backgroundColor: softGreen,
                    side: const BorderSide(color: borderSoft),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    labelStyle: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: brandDeep,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard() {
    final categories = TransactionCategory.forType(_type);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: inkGreen,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in categories)
                  ChoiceChip(
                    avatar: Icon(
                      categoryIcon(category),
                      size: 16,
                      color: _category == category
                          ? brandDeep
                          : categoryColor(category),
                    ),
                    label: Text(category.label),
                    selected: _category == category,
                    showCheckmark: false,
                    selectedColor: softGreen,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _category == category ? brandDeep : textMuted,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                      side: BorderSide(
                        color: _category == category
                            ? brandGreen
                            : borderSoft,
                      ),
                    ),
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _pickDate,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderSoft),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: infoBlue.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: infoBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tanggal transaksi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: inkGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateFull.format(_selectedDate),
                      style: const TextStyle(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteField() {
    return TextFormField(
      controller: _noteController,
      maxLength: 100,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Catatan (opsional)',
        hintText: 'Contoh: jajan bakso bareng teman',
        prefixIcon: Icon(Icons.notes),
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildOfflineNote() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.lock_outline, size: 15, color: textMuted),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'Data transaksi hanya disimpan di perangkatmu. '
            'Tidak dikirim ke internet.',
            style: TextStyle(fontSize: 11, height: 1.4, color: textMuted),
          ),
        ),
      ],
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.12) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? color : borderSoft,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: selected ? color : textMuted),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? color : textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
