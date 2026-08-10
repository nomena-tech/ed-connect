import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Avatar circulaire affichant les initiales avec un fond coloré déterministe
/// basé sur l'ID (assure une couleur stable pour chaque utilisateur).
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.imageUrl,
    this.userId,
    this.size = 40,
    this.role,
  });

  final String initials;
  final String? imageUrl;
  final String? userId;
  final double size;
  final String? role;

  Color _backgroundFor(String seed) {
    if (seed.isEmpty) return AppColors.primary;
    final palette = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.success,
      AppColors.info,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFFF59E0B),
    ];
    return palette[seed.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _backgroundFor(userId ?? initials);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor.withValues(alpha: 0.15),
        border: Border.all(color: bgColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _initials(bgColor),
              ),
            )
          : _initials(bgColor),
    );
  }

  Widget _initials(Color color) => Center(
        child: Text(
          initials,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.4,
          ),
        ),
      );
}