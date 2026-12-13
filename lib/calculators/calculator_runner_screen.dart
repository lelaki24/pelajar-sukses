import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_assets.dart';
import '../utils/currency_input_formatter.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_center.dart';
import 'calc_engine.dart';

/// Halaman penggerak untuk semua kalkulator di katalog.
class CalculatorRunnerScreen extends StatefulWidget {
  const CalculatorRunnerScreen({super.key, required this.definition});

  final CalculatorDefinition definition;

  @override
  State<CalculatorRunnerScreen> createState() =>
      _CalculatorRunnerScreenState();
}

class _CalculatorRunnerScreenState extends State<CalculatorRunnerScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Map<String, String> _choices = <String, String>{};

  CalcResult? _result;
  bool _loadingInitial = false;
  bool _savingLimit = false;

  CalculatorDefinition get _definition => widget.definition;

  @override
  void initState() {
    super.initState();
    for (final field in _definition.fields) {
      if (field.isChoice) {
        _choices[field.key] = field.initialChoice ??
            (field.choices.isEmpty ? '' : field.choices.first.value);
      } else {
        _controllers[field.key] =
            TextEditingController(text: _initialText(field));
      }
    }
    _loadInitialValues();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _initialText(CalcField field) {
    if (field.initialValue == 0) {
      return '';
    }
    switch (field.kind) {
      case CalcFieldKind.money:
        return formatCurrencyText(field.initialValue);
      case CalcFieldKind.integer:
        return field.initialValue.round().toString();
      case CalcFieldKind.decimal:
        return _trimNumber(field.initialValue.toDouble());
      case CalcFieldKind.choice:
        return '';
    }
  }

  String _trimNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toString();
  }

  Future<void> _loadInitialValues() async {
    final loader = _definition.initialValues;
    if (loader == null) {
      return;
    }
    setState(() => _loadingInitial = true);
    try {
      final values = await loader();
      if (!mounted) {
        return;
      }
      for (final field in _definition.fields) {
        final value = values[field.key];
        if (value == null || field.isChoice) {
          continue;
        }
        final controller = _controllers[field.key];
        if (controller == null) {
          continue;
        }
        controller.text = _textForValue(field, value);
      }
      setState(() => _loadingInitial = false);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _loadingInitial = false);
    }
  }

  String _textForValue(CalcField field, Object value) {
    final numeric = value is num ? value : num.tryParse('$value') ?? 0;
    if (numeric <= 0) {
      return '';
    }
    switch (field.kind) {
      case CalcFieldKind.money:
        return formatCurrencyText(numeric);
      case CalcFieldKind.integer:
        return numeric.round().toString();
      case CalcFieldKind.decimal:
        return _trimNumber(numeric.toDouble());
      case CalcFieldKind.choice:
        return '';
    }
  }

  num? _parseField(CalcField field, String raw) {
    final text = raw.trim();
    if (text.isEmpty) {
      return field.optional ? 0 : null;
    }
    switch (field.kind) {
      case CalcFieldKind.money:
        return parseCurrencyText(text).toDouble();
      case CalcFieldKind.integer:
        return int.tryParse(text);
      case CalcFieldKind.decimal:
        return double.tryParse(text.replaceAll(',', '.'));
      case CalcFieldKind.choice:
        return null;
    }
  }

  String? _validateField(CalcField field, String? raw) {
    if (field.isChoice) {
      return null;
    }
    final text = (raw ?? '').trim();
    if (text.isEmpty) {
      return field.optional
          ? null
          : 'Isi ${field.label.toLowerCase()} dulu ya';
    }
    final value = _parseField(field, text);
    if (value == null) {
      return 'Format angka belum pas';
    }
    if (value < 0) {
      return 'Tidak boleh angka negatif';
    }
    if (!field.optional &&
        value == 0 &&
        field.kind != CalcFieldKind.decimal) {
      return 'Isi lebih dari 0 ya';
    }
    return null;
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final values = <String, dynamic>{};
    for (final field in _definition.fields) {
      if (field.isChoice) {
        values[field.key] = _choices[field.key];
      } else {
        final controller = _controllers[field.key];
        values[field.key] = _parseField(field, controller?.text ?? '') ?? 0;
      }
    }
    setState(() => _result = _definition.compute(CalcInputs(values)));
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    setState(() {
      for (final field in _definition.fields) {
        if (field.isChoice) {
          _choices[field.key] = field.initialChoice ??
              (field.choices.isEmpty ? '' : field.choices.first.value);
        } else {
          _controllers[field.key]?.text = _initialText(field);
        }
      }
      _result = null;
    });
  }

  Future<void> _saveLimit(double value) async {
    if (_savingLimit) {
      return;
    }
    setState(() => _savingLimit = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(PrefKeys.dailyJajanLimit, value);
      await prefs.setString(
        PrefKeys.dailyJajanSetAt,
        DateTime.now().toIso8601String(),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Batas jajan harian tersimpan di Profil ✓'),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi ya.')),
      );
    } finally {
      if (mounted) {
        setState(() => _savingLimit = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: _definition.title,
            subtitle: _definition.description,
            icon: _definition.icon,
            trailing: IconButton(
              tooltip: 'Reset isian',
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt, color: inkGreen),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 40),
              child: ResponsiveCenter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildInputsCard(),
                      const SizedBox(height: 16),
                      GradientButton(
                        label: 'Hitung Sekarang',
                        icon: Icons.calculate,
                        onPressed: _calculate,
                      ),
                      if (_result != null) ...[
                        const SizedBox(height: 22),
                        _ResultSection(
                          result: _result!,
                          savingLimit: _savingLimit,
                          onSaveLimit: _saveLimit,
                        ),
                      ],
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

  Widget _buildInputsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _definition.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.edit_note,
                    color: _definition.color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Isi data kamu',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: inkGreen,
                    ),
                  ),
                ),
                if (_loadingInitial)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            for (var index = 0; index < _definition.fields.length; index++) ...[
              _buildField(_definition.fields[index]),
              if (index < _definition.fields.length - 1)
                const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField(CalcField field) {
    if (field.isChoice) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: inkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final choice in field.choices)
                ChoiceChip(
                  label: Text(choice.label),
                  selected: _choices[field.key] == choice.value,
                  showCheckmark: false,
                  selectedColor: softGreen,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _choices[field.key] == choice.value
                        ? brandDeep
                        : textMuted,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: BorderSide(
                      color: _choices[field.key] == choice.value
                          ? brandGreen
                          : borderSoft,
                    ),
                  ),
                  onSelected: (_) =>
                      setState(() => _choices[field.key] = choice.value),
                ),
            ],
          ),
        ],
      );
    }

    final isMoney = field.kind == CalcFieldKind.money;
    final isInteger = field.kind == CalcFieldKind.integer;
    return TextFormField(
      controller: _controllers[field.key],
      keyboardType: isInteger
          ? TextInputType.number
          : isMoney
              ? TextInputType.number
              : const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: isMoney
          ? const <TextInputFormatter>[CurrencyInputFormatter()]
          : isInteger
              ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
              : <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.hint,
        helperText: field.helper ?? (field.optional ? 'Opsional' : null),
        prefixText: isMoney ? 'Rp ' : null,
        suffixText: field.kind == CalcFieldKind.decimal ? '%' : null,
      ),
      validator: (value) => _validateField(field, value),
      textInputAction: TextInputAction.next,
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({
    required this.result,
    required this.savingLimit,
    required this.onSaveLimit,
  });

  final CalcResult result;
  final bool savingLimit;
  final ValueChanged<double> onSaveLimit;

  @override
  Widget build(BuildContext context) {
    final slices = result.slices
        .where((slice) => slice.value > 0)
        .toList(growable: false);
    final totalSlice =
        slices.fold<double>(0, (sum, slice) => sum + slice.value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: brandGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: brandGreen.withValues(alpha: 0.35),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (result.headlineLabel != null)
                Text(
                  result.headlineLabel!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                    color: inkGreen.withValues(alpha: 0.68),
                  ),
                ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  result.headlineValue,
                  style: numberTextStyle.copyWith(
                    fontSize: 28,
                    color: inkGreen,
                  ),
                ),
              ),
              if (result.headlineCaption != null) ...[
                const SizedBox(height: 4),
                Text(
                  result.headlineCaption!,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: inkGreen.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (slices.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SlicesCard(slices: slices, total: totalSlice),
        ],
        if (result.rows.isNotEmpty) ...[
          const SizedBox(height: 14),
          _RowsCard(rows: result.rows),
        ],
        if (result.tips.isNotEmpty) ...[
          const SizedBox(height: 14),
          _TipsCard(tips: result.tips),
        ],
        if (result.savableDailyLimit != null) ...[
          const SizedBox(height: 18),
          GradientButton(
            label: 'Simpan ke Profil',
            icon: Icons.bookmark_add,
            loading: savingLimit,
            onPressed: () => onSaveLimit(result.savableDailyLimit!),
          ),
        ],
      ],
    );
  }
}
class _SlicesCard extends StatelessWidget {
  const _SlicesCard({required this.slices, required this.total});

  final List<CalcSlice> slices;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 136,
              height: 136,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 40,
                  startDegreeOffset: -90,
                  sections: [
                    for (final slice in slices)
                      PieChartSectionData(
                        value: slice.value,
                        color: slice.color,
                        radius: 36,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final slice in slices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: slice.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              slice.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: inkGreen,
                              ),
                            ),
                          ),
                          Text(
                            formatPercent(
                              total <= 0 ? 0 : slice.value / total * 100,
                            ),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.rows});

  final List<CalcRow> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            for (var index = 0; index < rows.length; index++) ...[
              _ResultRowView(row: rows[index]),
              if (index < rows.length - 1) const Divider(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultRowView extends StatelessWidget {
  const _ResultRowView({required this.row});

  final CalcRow row;

  @override
  Widget build(BuildContext context) {
    final value = row.amount != null
        ? formatRupiah(row.amount!)
        : (row.text ?? '');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(top: 5),
          decoration: BoxDecoration(
            color: row.color ?? brandGreen,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: inkGreen,
                ),
              ),
              if (row.caption != null) ...[
                const SizedBox(height: 2),
                Text(
                  row.caption!,
                  style: const TextStyle(fontSize: 11, color: textMuted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: numberTextStyle.copyWith(
                fontSize: 13,
                color: row.color ?? inkGreen,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class _TipsCard extends StatelessWidget {
  const _TipsCard({required this.tips});

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: softGreenGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                size: 18,
                color: warningOrange,
              ),
              SizedBox(width: 8),
              Text(
                'Catatan & tips',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: inkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '•  ',
                    style: TextStyle(
                      color: brandDeep,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}



