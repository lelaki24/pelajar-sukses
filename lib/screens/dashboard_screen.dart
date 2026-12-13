import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/transaction_repository.dart';
import '../data/transaction_store.dart';
import '../models/education_level.dart';
import '../models/transaction_model.dart';
import '../utils/app_assets.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/education_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/gradient_button.dart';
import '../widgets/responsive_center.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_tile.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onOpenHistory,
    this.onOpenSettings,
    this.onAddTransaction,
  });

  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onAddTransaction;

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  String _nickname = 'Pelajar Hebat';
  EducationLevel _level = EducationLevel.smaSmk;
  double _balance = 0;
  double _incomeThisMonth = 0;
  double _expenseThisMonth = 0;
  double _dailyLimit = 0;
  double _todayJajan = 0;
  List<MonthTotal> _months = const <MonthTotal>[];
  List<TransactionModel> _recent = const <TransactionModel>[];
  int _totalTransactions = 0;
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nickname = prefs.getString(PrefKeys.nickname) ?? 'Pelajar Hebat';
      final level = EducationLevel.fromStorage(
        prefs.getString(PrefKeys.educationLevel),
      );
      final dailyLimit = prefs.getDouble(PrefKeys.dailyJajanLimit) ?? 0;

      final repository = TransactionRepository.instance;
      final balance = await repository.totalBalance();
      final summary = await repository.summaryForMonth(DateTime.now());
      final months = await repository.lastSixMonths();
      final all = await repository.fetchAll();
      final todayJajan = await repository.expenseTotalForDay(
        DateTime.now(),
        category: TransactionCategory.jajan,
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _nickname = nickname;
        _level = level;
        _dailyLimit = dailyLimit;
        _balance = balance;
        _incomeThisMonth = summary.income;
        _expenseThisMonth = summary.expense;
        _months = months;
        _recent = all.take(4).toList(growable: false);
        _totalTransactions = all.length;
        _todayJajan = todayJajan;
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: refresh,
        color: brandDeep,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 110),
              child: ResponsiveCenter(
                child: _hasError ? _buildErrorState() : _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildBalanceCard(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MiniSummaryCard(
                title: 'Pemasukan',
                amount: _incomeThisMonth,
                icon: Icons.arrow_upward,
                color: successGreen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniSummaryCard(
                title: 'Pengeluaran',
                amount: _expenseThisMonth,
                icon: Icons.arrow_downward,
                color: errorRed,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildDailyLimitCard(),
        const SizedBox(height: 16),
        if (_totalTransactions == 0) _buildWelcomeEmpty() else ..._buildRecent(),
        const SizedBox(height: 16),
        _buildChartCard(),
      ],
    );
  }

  Widget _buildErrorState() {
    return EmptyState(
      icon: Icons.cloud_off,
      title: 'Data belum bisa dimuat',
      message:
          'Tenang, datamu tetap aman di perangkat. Coba muat ulang sebentar ya.',
      actionLabel: 'Coba Lagi',
      onAction: refresh,
    );
  }

  Widget _buildHeader() {
    final safeName =
        _nickname.trim().isEmpty ? 'Pelajar Hebat' : _nickname.trim();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE6F8D2), Color(0xFFF6FCE6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: ResponsiveCenter(
            child: Row(
              children: [
                const AppLogo(size: 64, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PELAJAR SUKSES',
                        style: TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w800,
                          color: brandDeep,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Hai, $safeName 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: inkGreen,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          EducationBadge(level: _level),
                          Text(
                            dateFull.format(DateTime.now()),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: inkGreen.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Material(
                  color: Colors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: widget.onOpenSettings,
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.settings_outlined,
                        color: brandDeep,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: brandGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: brandGreen.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(right: -26, top: -34, child: _decorCircle(132, 0.16)),
          Positioned(right: 44, bottom: -54, child: _decorCircle(104, 0.12)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      color: inkGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Total Saldo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: inkGreen,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    monthLabel(DateTime.now()),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: inkGreen.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatRupiah(_balance),
                  style: numberTextStyle.copyWith(
                    fontSize: 32,
                    color: inkGreen,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Saldo gabungan dari semua transaksi',
                style: TextStyle(
                  fontSize: 11.5,
                  color: inkGreen.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _decorCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  Widget _buildDailyLimitCard() {
    if (_dailyLimit <= 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: borderSoft),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: warningOrange.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.icecream,
                color: warningOrange,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Batas jajan belum diatur',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: inkGreen,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Atur batas harian agar jajan tetap aman.',
                    style: TextStyle(fontSize: 11.5, color: textMuted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: widget.onOpenSettings,
              child: const Text('Atur'),
            ),
          ],
        ),
      );
    }

    final sisa = _dailyLimit - _todayJajan;
    final lewat = sisa < 0;
    final ratio = (_todayJajan / _dailyLimit).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderSoft),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: inkGreen.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: warningOrange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.icecream,
                  color: warningOrange,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jatah jajan hari ini',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: inkGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Terpakai ${formatRupiah(_todayJajan)} dari '
                      '${formatRupiah(_dailyLimit)}',
                      style: numberTextStyle.copyWith(
                        fontSize: 11.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                lewat
                    ? 'Lewat ${formatRupiah(-sisa)}'
                    : 'Sisa ${formatRupiah(sisa)}',
                textAlign: TextAlign.right,
                style: numberTextStyle.copyWith(
                  fontSize: 12.5,
                  color: lewat ? errorRed : successGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 9,
              backgroundColor: borderSoft,
              color: lewat ? errorRed : brandGreen,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  lewat
                      ? 'Besok lebih hemat ya, kamu pasti bisa!'
                      : 'Jajan hari ini masih dalam batas aman.',
                  style: const TextStyle(fontSize: 11, color: textMuted),
                ),
              ),
              TextButton(
                onPressed: widget.onOpenSettings,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Atur batas',
                  style: TextStyle(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeEmpty() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: softGreenGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderSoft),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderSoft),
                ),
                child: const Icon(
                  Icons.rocket_launch,
                  color: brandDeep,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum ada transaksi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: inkGreen,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Catat uang saku pertamamu, nanti grafik dan saldo '
                      'otomatis muncul di sini.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: 'Catat Transaksi Pertama',
            icon: Icons.add,
            expand: false,
            onPressed: widget.onAddTransaction,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRecent() {
    return [
      SectionHeader(
        title: 'Transaksi Terbaru',
        emoji: '🧾',
        actionLabel: 'Lihat semua',
        onAction: widget.onOpenHistory,
      ),
      const SizedBox(height: 10),
      for (final transaction in _recent)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TransactionTile(transaction: transaction),
        ),
    ];
  }

  Widget _buildChartCard() {
    final hasData =
        _months.any((month) => month.income > 0 || month.expense > 0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.insert_chart_outlined, size: 20, color: brandDeep),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Arus Kas 6 Bulan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: inkGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            const Text(
              'Pemasukan vs pengeluaran tiap bulan',
              style: TextStyle(fontSize: 11.5, color: textMuted),
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _LegendDot(color: successGreen, label: 'Pemasukan'),
                _LegendDot(color: errorRed, label: 'Pengeluaran'),
              ],
            ),
            const SizedBox(height: 14),
            if (!hasData)
              Container(
                height: 170,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: backgroundLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderSoft),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bar_chart,
                      size: 38,
                      color: Color(0xFFA9BCA4),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Grafik muncul setelah ada transaksi',
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
              )
            else
              SizedBox(height: 210, child: BarChart(_buildChartData())),
          ],
        ),
      ),
    );
  }

  BarChartData _buildChartData() {
    var maxValue = 0.0;
    for (final month in _months) {
      maxValue = math.max(maxValue, math.max(month.income, month.expense));
    }
    final maxY = maxValue <= 0 ? 1.0 : maxValue * 1.25;
    final interval = maxY / 4;

    return BarChartData(
      minY: 0,
      maxY: maxY,
      alignment: BarChartAlignment.spaceAround,
      barGroups: [
        for (var index = 0; index < _months.length; index++)
          BarChartGroupData(
            x: index,
            barsSpace: 3,
            barRods: [
              BarChartRodData(
                toY: _months[index].income,
                color: successGreen,
                width: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              BarChartRodData(
                toY: _months[index].expense,
                color: errorRed,
                width: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
      ],
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 46,
            interval: interval,
            getTitlesWidget: (value, meta) {
              if (value == 0) {
                return const SizedBox.shrink();
              }
              return Text(
                compactRupiah(value),
                style: numberTextStyle.copyWith(
                  fontSize: 9.5,
                  color: textMuted,
                ),
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 26,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= _months.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  monthShortFormat.format(_months[index].month),
                  style: const TextStyle(fontSize: 9.5, color: textMuted),
                ),
              );
            },
          ),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: interval,
        getDrawingHorizontalLine: (value) =>
            const FlLine(color: borderSoft, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => inkGreen,
          getTooltipItem: (group, groupIndex, rod, rodIndex) =>
              BarTooltipItem(
            formatRupiah(rod.toY),
            const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniSummaryCard extends StatelessWidget {
  const _MiniSummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              style: numberTextStyle.copyWith(fontSize: 15, color: color),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            monthLabel(DateTime.now()),
            style: const TextStyle(fontSize: 10.5, color: textMuted),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textMuted,
          ),
        ),
      ],
    );
  }
}
