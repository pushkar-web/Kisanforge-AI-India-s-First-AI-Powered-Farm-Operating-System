/// KisanForge AI - App Logo Widget
/// Consistent app logo/icon used throughout the app

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// App logo widget that displays the KisanForge AI icon from assets
class AppLogo extends StatelessWidget {
  final double size;
  final bool showBackground;
  final Color? backgroundColor;
  final Color? iconColor;
  final double borderRadius;

  const AppLogo({
    super.key,
    this.size = 40,
    this.showBackground = true,
    this.backgroundColor,
    this.iconColor,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Colors.white.withOpacity(0.2);

    if (!showBackground) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius * 0.5),
        child: Image.asset(
          'assets/icons/launcher_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius * 0.8),
        child: Image.asset(
          'assets/icons/launcher_icon.png',
          width: size * 0.8,
          height: size * 0.8,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// App logo with gradient background
class AppLogoGradient extends StatelessWidget {
  final double size;
  final double borderRadius;

  const AppLogoGradient({
    super.key,
    this.size = 48,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          'assets/icons/launcher_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// Large app logo for splash screen and onboarding
class AppLogoLarge extends StatelessWidget {
  final double size;
  final bool withShadow;

  const AppLogoLarge({
    super.key,
    this.size = 120,
    this.withShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: withShadow
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: Image.asset(
          'assets/icons/launcher_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
