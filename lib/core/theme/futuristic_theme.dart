/// KisanForge AI - Futuristic Theme Extension
/// Advanced glassmorphism, neon accents, and cyber-agricultural aesthetics

import 'dart:ui';
import 'package:flutter/material.dart';

/// Futuristic color palette with neon and cyber elements
class FuturisticColors {
  FuturisticColors._();

  // Neon Accent Colors
  static const Color neonGreen = Color(0xFF00FF87);
  static const Color neonCyan = Color(0xFF00F5FF);
  static const Color neonBlue = Color(0xFF007BFF);
  static const Color neonPurple = Color(0xFFBF00FF);
  static const Color neonPink = Color(0xFFFF006E);
  static const Color neonOrange = Color(0xFFFF9500);
  static const Color neonYellow = Color(0xFFFFE500);

  // Holographic Colors
  static const Color holoGreen = Color(0xFF39FF14);
  static const Color holoCyan = Color(0xFF00FFFF);
  static const Color holoMagenta = Color(0xFFFF00FF);

  // Dark Backgrounds for contrast
  static const Color darkBackground = Color(0xFF0A0E17);
  static const Color darkSurface = Color(0xFF121820);
  static const Color darkCard = Color(0xFF1A222D);
  static const Color darkElevated = Color(0xFF232D3B);

  // Glass Effect Colors
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassHighlight = Color(0x4DFFFFFF);

  // Agricultural Cyber Colors
  static const Color cyberSoil = Color(0xFF3D2914);
  static const Color cyberLeaf = Color(0xFF00C853);
  static const Color cyberGrain = Color(0xFFFFD54F);
  static const Color cyberWater = Color(0xFF00B8D4);
  static const Color cyberSun = Color(0xFFFF6D00);

  // Status Colors with Glow
  static const Color statusHealthy = Color(0xFF00E676);
  static const Color statusWarning = Color(0xFFFFAB00);
  static const Color statusCritical = Color(0xFFFF1744);
  static const Color statusInfo = Color(0xFF00B0FF);

  // Gradient Collections
  static const List<Color> primaryGradientColors = [
    Color(0xFF00C853),
    Color(0xFF00E676),
    Color(0xFF00FF87),
  ];

  static const List<Color> secondaryGradientColors = [
    Color(0xFF00B8D4),
    Color(0xFF00E5FF),
    Color(0xFF00F5FF),
  ];

  static const List<Color> accentGradientColors = [
    Color(0xFFFF6D00),
    Color(0xFFFF9100),
    Color(0xFFFFAB00),
  ];

  static const List<Color> holographicGradientColors = [
    Color(0xFF00FF87),
    Color(0xFF00F5FF),
    Color(0xFFBF00FF),
    Color(0xFFFF006E),
    Color(0xFFFF9500),
    Color(0xFF00FF87),
  ];
}

/// Futuristic Gradients
class FuturisticGradients {
  FuturisticGradients._();

  static const LinearGradient primaryGlow = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF00FF87)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyberDawn = LinearGradient(
    colors: [Color(0xFF0A0E17), Color(0xFF1A222D), Color(0xFF2D3748)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient neonBorder = LinearGradient(
    colors: [
      Color(0xFF00FF87),
      Color(0xFF00F5FF),
      Color(0xFFBF00FF),
      Color(0xFF00FF87),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassOverlay = LinearGradient(
    colors: [Color(0x26FFFFFF), Color(0x0DFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const RadialGradient pulseGlow = RadialGradient(
    colors: [Color(0x4D00FF87), Color(0x0000FF87)],
    radius: 1.0,
  );

  static const LinearGradient healthyGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFFF6D00), Color(0xFFFFAB00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient criticalGradient = LinearGradient(
    colors: [Color(0xFFD50000), Color(0xFFFF1744)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static SweepGradient holographicSweep(double rotation) => SweepGradient(
        colors: FuturisticColors.holographicGradientColors,
        transform: GradientRotation(rotation),
      );
}

/// Futuristic Shadows with Glow Effects
class FuturisticShadows {
  FuturisticShadows._();

  static List<BoxShadow> neonGlow(Color color, {double intensity = 1.0}) => [
        BoxShadow(
          color: color.withOpacity(0.6 * intensity),
          blurRadius: 20 * intensity,
          spreadRadius: 2 * intensity,
        ),
        BoxShadow(
          color: color.withOpacity(0.3 * intensity),
          blurRadius: 40 * intensity,
          spreadRadius: 4 * intensity,
        ),
      ];

  static List<BoxShadow> subtleGlow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.2),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> elevatedCard = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: FuturisticColors.neonGreen.withOpacity(0.1),
      blurRadius: 30,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> insetGlow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.2),
          blurRadius: 8,
          spreadRadius: -4,
          offset: const Offset(0, 0),
        ),
      ];
}

/// Futuristic Border Decorations
class FuturisticBorders {
  FuturisticBorders._();

  static BoxDecoration glassBorder({
    double radius = 20,
    double borderWidth = 1.5,
    Color? accentColor,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: accentColor?.withOpacity(0.5) ?? FuturisticColors.glassBorder,
        width: borderWidth,
      ),
    );
  }

  static BoxDecoration gradientBorder({
    required Gradient gradient,
    double radius = 20,
    double borderWidth = 2,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: gradient,
    );
  }
}

/// Glass Effect Decoration Helper
class GlassDecoration {
  GlassDecoration._();

  static BoxDecoration create({
    double radius = 20,
    Color? tintColor,
    double opacity = 0.1,
    bool hasBorder = true,
    Color? borderColor,
    double borderWidth = 1,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: (tintColor ?? Colors.white).withOpacity(opacity),
      borderRadius: BorderRadius.circular(radius),
      border: hasBorder
          ? Border.all(
              color: borderColor ?? FuturisticColors.glassBorder,
              width: borderWidth,
            )
          : null,
      boxShadow: shadows,
    );
  }

  static BoxDecoration elevated({
    double radius = 20,
    Color accentColor = FuturisticColors.neonGreen,
  }) {
    return BoxDecoration(
      color: FuturisticColors.darkCard,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: accentColor.withOpacity(0.3),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.4),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: accentColor.withOpacity(0.1),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

/// Animated Gradient Painter for Custom Effects
class AnimatedGradientPainter extends CustomPainter {
  final double progress;
  final List<Color> colors;

  AnimatedGradientPainter({
    required this.progress,
    this.colors = const [
      FuturisticColors.neonGreen,
      FuturisticColors.neonCyan,
      FuturisticColors.neonPurple,
    ],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = SweepGradient(
        colors: [...colors, colors.first],
        transform: GradientRotation(progress * 2 * 3.14159),
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(20),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant AnimatedGradientPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Extension for easy color manipulation
extension ColorExtension on Color {
  Color withGlow(double amount) {
    return Color.lerp(this, Colors.white, amount) ?? this;
  }

  Color darken(double amount) {
    return Color.lerp(this, Colors.black, amount) ?? this;
  }

  Color get neonGlow => withGlow(0.3);
}
