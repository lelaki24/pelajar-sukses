import 'package:flutter/material.dart';

/// Jenjang pendidikan pelajar. Nilai `storageValue` disimpan di
/// SharedPreferences sehingga harus stabil.
enum EducationLevel {
  sd(
    storageValue: 'SD',
    label: 'SD',
    description: 'Sekolah Dasar',
    emoji: '🎒',
  ),
  smp(
    storageValue: 'SMP',
    label: 'SMP',
    description: 'Sekolah Menengah Pertama',
    emoji: '📗',
  ),
  smaSmk(
    storageValue: 'SMA/SMK',
    label: 'SMA/SMK',
    description: 'Sekolah Menengah Atas / Kejuruan',
    emoji: '📚',
  ),
  mahasiswa(
    storageValue: 'Mahasiswa',
    label: 'Mahasiswa',
    description: 'Kuliah, praktikum & organisasi',
    emoji: '🎓',
  );

  const EducationLevel({
    required this.storageValue,
    required this.label,
    required this.description,
    required this.emoji,
  });

  final String storageValue;
  final String label;
  final String description;
  final String emoji;

  IconData get icon {
    switch (this) {
      case EducationLevel.sd:
        return Icons.child_care;
      case EducationLevel.smp:
        return Icons.auto_stories;
      case EducationLevel.smaSmk:
        return Icons.school;
      case EducationLevel.mahasiswa:
        return Icons.workspace_premium;
    }
  }

  String get greeting {
    switch (this) {
      case EducationLevel.sd:
        return 'Pejuang sekolah dasar';
      case EducationLevel.smp:
        return 'Pelajar SMP yang hebat';
      case EducationLevel.smaSmk:
        return 'Pelajar SMA/SMK yang keren';
      case EducationLevel.mahasiswa:
        return 'Mahasiswa yang ambis';
    }
  }

  static EducationLevel fromStorage(String? value) {
    for (final level in EducationLevel.values) {
      if (level.storageValue == value) {
        return level;
      }
    }
    return EducationLevel.smaSmk;
  }
}
