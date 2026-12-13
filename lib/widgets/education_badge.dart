import 'package:flutter/material.dart';

import '../models/education_level.dart';
import '../utils/theme.dart';

/// Badge jenjang pendidikan dengan warna hijau lembut.
class EducationBadge extends StatelessWidget {
  const EducationBadge({
    super.key,
    required this.level,
    this.onTap,
  });

  final EducationLevel level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE7F8D3), Color(0xFFF4FBD9)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: brandGreen.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(level.icon, size: 14, color: brandDeep),
          const SizedBox(width: 6),
          Text(
            level.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: brandDeep,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return badge;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: badge,
    );
  }
}
