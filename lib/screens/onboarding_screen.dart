import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/education_level.dart';
import '../utils/app_assets.dart';
import '../utils/theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/gradient_button.dart';
import '../widgets/responsive_center.dart';
import 'main_shell.dart';

/// Pengalaman pertama kali membuka aplikasi: kenalan + pilih jenjang.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nicknameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _step = 0;
  EducationLevel _level = EducationLevel.smaSmk;
  bool _saving = false;

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_step == 1 && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (_step < 2) {
      setState(() => _step += 1);
    } else {
      _finish();
    }
  }

  void _goBack() {
    FocusScope.of(context).unfocus();
    if (_step > 0) {
      setState(() => _step -= 1);
    }
  }

  Future<void> _finish() async {
    if (_saving) {
      return;
    }
    final nickname = _nicknameController.text.trim();
    if (nickname.length < 2) {
      setState(() => _step = 1);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama panggilan minimal 2 huruf ya')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(PrefKeys.nickname, nickname);
      await prefs.setString(PrefKeys.educationLevel, _level.storageValue);
      await prefs.setBool(PrefKeys.firstLaunchDone, true);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan profil. Coba lagi ya.')),
      );
    }
  }

  String get _buttonLabel {
    switch (_step) {
      case 0:
        return 'Ayo Mulai';
      case 1:
        return 'Lanjut';
      default:
        return 'Masuk ke Beranda';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: softGreenGradient),
        child: SafeArea(
          child: ResponsiveCenter(
            maxWidth: 560,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildBrandRow(),
                  const SizedBox(height: 22),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    transitionBuilder: (child, animation) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0.06, 0),
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: slide, child: child),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_step),
                      child: _buildStep(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildStepDots(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (_step > 0) ...[
                        SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: _saving ? null : _goBack,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: brandDeep,
                              side: const BorderSide(color: borderSoft),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            child: const Text('Kembali'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: GradientButton(
                          label: _buttonLabel,
                          icon: _step == 2 ? Icons.arrow_forward : null,
                          loading: _saving,
                          onPressed: _saving ? null : _goNext,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      '100% offline · tanpa login · data milikmu sendiri',
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandRow() {
    return Row(
      children: [
        const AppLogo(size: 62, radius: 16),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PELAJAR SUKSES',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: inkGreen,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Teman cerdas atur uang saku',
                style: TextStyle(
                  fontSize: 12.5,
                  color: inkGreen.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderSoft),
          ),
          child: Text(
            '${_step + 1}/3',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: brandDeep,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < 3; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: index == _step ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              gradient: index == _step ? brandGradient : null,
              color: index == _step ? null : borderSoft,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildWelcomeCard();
      case 1:
        return _buildNicknameCard();
      default:
        return _buildEducationCard();
    }
  }

  Widget _buildWelcomeCard() {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              gradient: softGreenGradient,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('✨', style: TextStyle(fontSize: 26)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Halo, calon pelajar sukses! 👋',
            style: TextStyle(
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w900,
              color: inkGreen,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Atur uang saku, catat jajan, dan wujudkan impianmu. '
            'Semua tersimpan aman di perangkatmu sendiri.',
            style: TextStyle(fontSize: 13.5, height: 1.5, color: textMuted),
          ),
          const SizedBox(height: 20),
          const _FeatureRow(
            icon: Icons.account_balance_wallet,
            title: 'Catat pemasukan & pengeluaran',
            subtitle: 'Rapi dan gampang dibaca',
            color: brandDeep,
          ),
          const _FeatureRow(
            icon: Icons.calculate,
            title: '22 rumus keuangan pelajar',
            subtitle: 'Dari 50/30/20 sampai BEP',
            color: infoBlue,
          ),
          const _FeatureRow(
            icon: Icons.lock,
            title: '100% offline & privat',
            subtitle: 'Tanpa login, tanpa cloud',
            color: successGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildNicknameCard() {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              gradient: softGreenGradient,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('🪪', style: TextStyle(fontSize: 26)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Kenalan dulu yuk!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: inkGreen,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nama panggilan ini dipakai untuk menyapamu di Beranda.',
            style: TextStyle(fontSize: 13.5, height: 1.5, color: textMuted),
          ),
          const SizedBox(height: 18),
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _nicknameController,
              autofocus: true,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Nama panggilan',
                hintText: 'Contoh: Dinda',
                prefixIcon: Icon(Icons.person_outline),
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
              onFieldSubmitted: (_) => _goNext(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, size: 16, color: infoBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tenang, tidak ada akun atau login. Nama ini hanya '
                  'tersimpan di perangkatmu.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: inkGreen.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEducationCard() {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  gradient: softGreenGradient,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text('🎓', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kamu di jenjang apa?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: inkGreen,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Bisa diubah kapan saja di Profil.',
                      style: TextStyle(fontSize: 12.5, color: textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final level in EducationLevel.values) ...[
            _LevelTile(
              level: level,
              selected: _level == level,
              onTap: () => setState(() => _level = level),
            ),
            if (level != EducationLevel.values.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderSoft),
        boxShadow: [
          BoxShadow(
            color: brandDeep.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: inkGreen,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11.5, color: textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final EducationLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: selected ? brandGradient : null,
        color: selected ? null : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? brandGreen : borderSoft,
          width: selected ? 1.6 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: brandGreen.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Text(level.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: selected ? inkGreen : inkGreen,
                        ),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: selected
                              ? inkGreen.withValues(alpha: 0.72)
                              : textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? inkGreen.withValues(alpha: 0.16)
                        : Colors.transparent,
                    border: Border.all(
                      color: selected ? inkGreen : borderSoft,
                      width: 1.6,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 15, color: inkGreen)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
