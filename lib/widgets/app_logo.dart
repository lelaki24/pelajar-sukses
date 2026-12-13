import 'package:flutter/material.dart';

import '../utils/app_assets.dart';
import '../utils/theme.dart';

/// Menampilkan logo milik pengguna tanpa mengubah file aslinya.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 64,
    this.radius = 16,
    this.showShadow = true,
  });

  final double size;
  final double radius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        AppAssets.logo,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(gradient: softGreenGradient),
          child: Icon(
            Icons.school,
            color: brandDeep,
            size: size * 0.52,
          ),
        ),
      ),
    );

    if (!showShadow) {
      return image;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: brandDeep.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: image,
    );
  }
}
