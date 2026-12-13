import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/transaction_repository.dart';
import '../models/education_level.dart';
import '../utils/app_assets.dart';
import '../utils/currency_input_formatter.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/education_badge.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_center.dart';
import '../widgets/section_header.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.onChanged});

  final Future<void> Function()? onChanged;

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  String _nickname = 'Pelajar Hebat';
  EducationLevel _level = EducationLevel.smaSmk;
  double _dailyLimit = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) {
        return;
      }
      setState(() {
        _nickname = prefs.getString(PrefKeys.nickname) ?? 'Pelajar Hebat';
        _level = EducationLevel.fromStorage(
          prefs.getString(PrefKeys.educationLevel),
        );
        _dailyLimit = prefs.getDouble(PrefKeys.dailyJajanLimit) ?? 0;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    }
  }

  Future<void> _notifyChanged() async {
    await widget.onChanged?.call();
  }

  Future<void> _editNickname() async {
    final controller = TextEditingController(text: _nickname);
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Ubah Nama Panggilan'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama panggilan',
              hintText: 'Contoh: Dinda',
              counterText: '',
            ),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) {
                return 'Nama panggilan belum diisi';
              }
              if (text.length < 2) {
                return 'Minimal 2 huruf ya';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result == null || !mounted) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(PrefKeys.nickname, result);
      if (!mounted) {
        return;
      }
      setState(() => _nickname = result);
      await _notifyChanged();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama panggilan diperbarui ✓')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan nama. Coba lagi ya.')),
      );
    }
  }

  Future<void> _changeEducation() async {
    final result = await showModalBottomSheet<EducationLevel>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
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
            const Text(
              'Ganti Jenjang Pendidikan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: inkGreen,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih jenjang yang paling sesuai sekarang. Beranda akan '
              'langsung memperbarui badge-mu.',
              style: TextStyle(fontSize: 12.5, height: 1.45, color: textMuted),
            ),
            const SizedBox(height: 16),
            for (final level in EducationLevel.values) ...[
              _LevelOption(
                level: level,
                selected: _level == level,
                onTap: () => Navigator.pop(sheetContext, level),
              ),
              if (level != EducationLevel.values.last)
                const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );

    if (result == null || result == _level || !mounted) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(PrefKeys.educationLevel, result.storageValue);
      if (!mounted) {
        return;
      }
      setState(() => _level = result);
      await _notifyChanged();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jenjang diperbarui ke ${result.label} ✓')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan jenjang. Coba lagi ya.'),
        ),
      );
    }
  }

  Future<void> _editDailyLimit() async {
    final controller = TextEditingController(
      text: _dailyLimit > 0 ? formatCurrencyText(_dailyLimit) : '',
    );
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Batas Jajan Harian'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: const <TextInputFormatter>[
              CurrencyInputFormatter(),
            ],
            decoration: const InputDecoration(
              labelText: 'Batas jajan per hari',
              prefixText: 'Rp ',
              helperText: 'Beranda akan memantau jajan harianmu',
            ),
            validator: (value) {
              if (parseCurrencyText(value ?? '') <= 0) {
                return 'Masukkan nominal lebih dari 0';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          if (_dailyLimit > 0)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 0.0),
              child: const Text(
                'Nonaktifkan',
                style: TextStyle(color: errorRed),
              ),
            ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(
                  dialogContext,
                  parseCurrencyText(controller.text).toDouble(),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result == null || !mounted) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(PrefKeys.dailyJajanLimit, result);
      await prefs.setString(
        PrefKeys.dailyJajanSetAt,
        DateTime.now().toIso8601String(),
      );
      if (!mounted) {
        return;
      }
      setState(() => _dailyLimit = result);
      await _notifyChanged();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result > 0
                ? 'Batas jajan harian diperbarui ✓'
                : 'Batas jajan harian dinonaktifkan',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan batas jajan. Coba lagi ya.'),
        ),
      );
    }
  }

  Future<bool> _doubleConfirm({
    required String title,
    required String message,
    required String secondTitle,
    required String secondMessage,
  }) async {
    final first = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title),
        content: Text(message, style: const TextStyle(height: 1.45)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: errorRed),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
    if (first != true || !mounted) {
      return false;
    }

    final second = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(secondTitle),
        content: Text(secondMessage, style: const TextStyle(height: 1.45)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: errorRed),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
    return second ?? false;
  }

  Future<void> _deleteAllTransactions() async {
    final confirmed = await _doubleConfirm(
      title: 'Hapus semua transaksi?',
      message:
          'Seluruh riwayat pemasukan dan pengeluaran akan dihapus dari '
          'perangkat ini.',
      secondTitle: 'Tindakan ini tidak bisa dibatalkan. Yakin?',
      secondMessage:
          'Saldo, grafik, dan riwayat transaksi akan kembali kosong.',
    );
    if (!confirmed) {
      return;
    }
    try {
      await TransactionRepository.instance.deleteAll();
      if (!mounted) {
        return;
      }
      await _notifyChanged();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua transaksi telah dihapus')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus. Coba lagi ya.')),
      );
    }
  }

  Future<void> _resetApplication() async {
    final confirmed = await _doubleConfirm(
      title: 'Reset total aplikasi?',
      message:
          'Semua transaksi, nama panggilan, jenjang, dan batas jajan akan '
          'dihapus.',
      secondTitle: 'Aplikasi kembali seperti pertama kali dibuka. Yakin?',
      secondMessage:
          'Kamu akan diminta mengisi nama dan jenjang pendidikan lagi.',
    );
    if (!confirmed) {
      return;
    }
    try {
      await TransactionRepository.instance.deleteAll();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mereset. Coba lagi ya.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: Column(
        children: [
          const PageHeader(
            title: 'Profil & Pengaturan',
            subtitle: 'Atur identitas dan keamanan datamu',
            icon: Icons.person,
            showBack: false,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 40),
              child: ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProfileCard(),
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Profil Pelajar', emoji: '🪪'),
                    const SizedBox(height: 10),
                    _buildProfileMenu(),
                    const SizedBox(height: 20),
                    const SectionHeader(
                      title: 'Keuangan & Jajan',
                      emoji: '💸',
                    ),
                    const SizedBox(height: 10),
                    _buildFinanceMenu(),
                    const SizedBox(height: 20),
                    _buildPrivacyCard(),
                    const SizedBox(height: 16),
                    _buildDangerCard(),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        'PELAJAR SUKSES v1.0.0 · Offline Edition',
                        style: TextStyle(fontSize: 11, color: textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: softGreenGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderSoft),
      ),
      child: Row(
        children: [
          const AppLogo(size: 64, radius: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: inkGreen,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 8,
                  runSpacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    EducationBadge(level: _level),
                    Text(
                      _level.greeting,
                      style: const TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah nama panggilan',
            onPressed: _editNickname,
            icon: const Icon(Icons.edit_outlined, color: brandDeep),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenu() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.badge_outlined,
            color: brandDeep,
            title: 'Nama Panggilan',
            subtitle: _nickname,
            onTap: _editNickname,
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.school_outlined,
            color: infoBlue,
            title: 'Jenjang Pendidikan',
            subtitle: '${_level.label} · ${_level.description}',
            onTap: _changeEducation,
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceMenu() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.icecream_outlined,
            color: warningOrange,
            title: 'Batas Jajan Harian',
            subtitle: _dailyLimit > 0
                ? '${formatRupiah(_dailyLimit)} per hari'
                : 'Belum diatur',
            onTap: _editDailyLimit,
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.delete_sweep_outlined,
            color: errorRed,
            title: 'Hapus Semua Transaksi',
            subtitle: 'Riwayat kosong, profil tetap tersimpan',
            danger: true,
            onTap: _deleteAllTransactions,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: softGreenGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderSoft),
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
                  color: successGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: successGreen,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '100% Offline & Privat',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: inkGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Data transaksi dan profil hanya tersimpan di perangkatmu. '
            'Tidak ada login, cloud, iklan, atau pelacakan.',
            style: TextStyle(fontSize: 12.5, height: 1.5, color: textMuted),
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoPill(icon: Icons.person_off_outlined, label: 'Tanpa akun'),
              _InfoPill(icon: Icons.wifi_off, label: 'Tanpa internet'),
              _InfoPill(icon: Icons.phone_android, label: 'Data lokal'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDangerCard() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: _SettingsTile(
        icon: Icons.restart_alt,
        color: errorRed,
        title: 'Reset Total Aplikasi',
        subtitle: 'Kembali ke onboarding, semua data dihapus',
        danger: true,
        onTap: _resetApplication,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: danger ? errorRed : inkGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, size: 18, color: textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: brandDeep),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: brandDeep,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelOption extends StatelessWidget {
  const _LevelOption({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final EducationLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? softGreen : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? brandGreen : borderSoft,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(level.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: inkGreen,
                      ),
                    ),
                    Text(
                      level.description,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: brandDeep, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

