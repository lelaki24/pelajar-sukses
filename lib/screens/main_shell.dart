import 'package:flutter/material.dart';

import '../utils/theme.dart';
import 'add_transaction_screen.dart';
import 'calculators_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

/// Kerangka utama dengan navigasi bawah yang ceria dan FAB catat transaksi.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<DashboardScreenState> _dashboardKey =
      GlobalKey<DashboardScreenState>();
  final GlobalKey<TransactionsScreenState> _transactionsKey =
      GlobalKey<TransactionsScreenState>();
  final GlobalKey<SettingsScreenState> _settingsKey =
      GlobalKey<SettingsScreenState>();

  int _index = 0;

  Future<void> _openAddTransaction() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddTransactionScreen()),
    );
    if (saved == true) {
      await _refreshAll();
    }
  }

  Future<void> _refreshAll() async {
    await _dashboardKey.currentState?.refresh();
    await _transactionsKey.currentState?.refresh();
    await _settingsKey.currentState?.refresh();
  }

  void _selectTab(int index) {
    if (_index == index) {
      return;
    }
    setState(() => _index = index);
    if (index == 0) {
      _dashboardKey.currentState?.refresh();
    } else if (index == 1) {
      _transactionsKey.currentState?.refresh();
    } else if (index == 3) {
      _settingsKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(
            key: _dashboardKey,
            onOpenHistory: () => _selectTab(1),
            onOpenSettings: () => _selectTab(3),
            onAddTransaction: _openAddTransaction,
          ),
          TransactionsScreen(
            key: _transactionsKey,
            onChanged: _refreshAll,
          ),
          const CalculatorsScreen(),
          SettingsScreen(
            key: _settingsKey,
            onChanged: _refreshAll,
          ),
        ],
      ),
      floatingActionButton: _index <= 1
          ? FloatingActionButton(
              onPressed: _openAddTransaction,
              tooltip: 'Catat transaksi',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  Widget _buildNavigationBar() {
    const items = <_NavItemData>[
      _NavItemData(
        label: 'Beranda',
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
      ),
      _NavItemData(
        label: 'Riwayat',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long,
      ),
      _NavItemData(
        label: 'Rumus',
        icon: Icons.calculate_outlined,
        activeIcon: Icons.calculate,
      ),
      _NavItemData(
        label: 'Profil',
        icon: Icons.person_outline,
        activeIcon: Icons.person,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: inkGreen.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavButton(
                    data: items[index],
                    selected: _index == index,
                    onTap: () => _selectTab(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? brandGradient : null,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? data.activeIcon : data.icon,
                size: 22,
                color: selected ? inkGreen : textMuted,
              ),
              const SizedBox(height: 2),
              Text(
                data.label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? inkGreen : textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
