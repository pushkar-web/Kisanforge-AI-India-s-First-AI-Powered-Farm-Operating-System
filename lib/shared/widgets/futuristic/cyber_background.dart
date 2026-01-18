/// KisanForge AI - Animated Cyber Background
/// Particle effects, grid lines, and dynamic glow animations

import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../core/theme/futuristic_theme.dart';

class CyberBackground extends StatefulWidget {
  final Widget child;
  final bool showGrid;
  final bool showParticles;
  final bool showGlow;
  final Color primaryColor;
  final Color secondaryColor;
  final int particleCount;

  const CyberBackground({
    super.key,
    required this.child,
    this.showGrid = true,
    this.showParticles = true,
    this.showGlow = true,
    this.primaryColor = FuturisticColors.neonGreen,
    this.secondaryColor = FuturisticColors.neonCyan,
    this.particleCount = 50,
  });

  @override
  State<CyberBackground> createState() => _CyberBackgroundState();
}

class _CyberBackgroundState extends State<CyberBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _initParticles();
  }

  void _initParticles() {
    _particles = List.generate(widget.particleCount, (index) {
      return Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 3 + 1,
        speed: _random.nextDouble() * 0.3 + 0.1,
        opacity: _random.nextDouble() * 0.5 + 0.2,
        color: _random.nextBool() ? widget.primaryColor : widget.secondaryColor,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                FuturisticColors.darkBackground,
                FuturisticColors.darkSurface,
                FuturisticColors.darkBackground,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        // Grid pattern
        if (widget.showGrid)
          CustomPaint(
            size: Size.infinite,
            painter: CyberGridPainter(
              color: widget.primaryColor.withOpacity(0.05),
            ),
          ),

        // Animated particles
        if (widget.showParticles)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: ParticlePainter(
                  particles: _particles,
                  progress: _controller.value,
                ),
              );
            },
          ),

        // Glow orbs
        if (widget.showGlow) ...[
          Positioned(
            top: -100,
            right: -100,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final pulse =
                    math.sin(_controller.value * math.pi * 2) * 0.3 + 0.7;
                return Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        widget.primaryColor.withOpacity(0.15 * pulse),
                        widget.primaryColor.withOpacity(0.05 * pulse),
                        Colors.transparent,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final pulse =
                    math.cos(_controller.value * math.pi * 2) * 0.3 + 0.7;
                return Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        widget.secondaryColor.withOpacity(0.1 * pulse),
                        widget.secondaryColor.withOpacity(0.03 * pulse),
                        Colors.transparent,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],

        // Content
        widget.child,
      ],
    );
  }
}

class Particle {
  double x;
  double y;
  final double size;
  final double speed;
  final double opacity;
  final Color color;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.color,
  });
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ParticlePainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      // Update position based on progress
      final y = (particle.y + progress * particle.speed) % 1.0;
      final x = particle.x +
          math.sin(progress * math.pi * 2 + particle.y * 10) * 0.02;

      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class CyberGridPainter extends CustomPainter {
  final Color color;
  final double gridSize;

  CyberGridPainter({
    required this.color,
    this.gridSize = 40,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5;

    // Vertical lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CyberGridPainter oldDelegate) => false;
}

/// Scanning line effect widget
class ScanningLine extends StatefulWidget {
  final Color color;
  final Duration duration;

  const ScanningLine({
    super.key,
    this.color = FuturisticColors.neonCyan,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<ScanningLine> createState() => _ScanningLineState();
}

class _ScanningLineState extends State<ScanningLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: ScanningLinePainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class ScanningLinePainter extends CustomPainter {
  final double progress;
  final Color color;

  ScanningLinePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = progress * size.height;

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          color.withOpacity(0.5),
          color,
          color.withOpacity(0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
      ).createShader(Rect.fromLTWH(0, y - 20, size.width, 40));

    canvas.drawRect(
      Rect.fromLTWH(0, y - 2, size.width, 4),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ScanningLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
