import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedCyberBackground extends StatefulWidget {
  final Widget child;
  final Color primaryColor;
  final Color secondaryColor;

  const AnimatedCyberBackground({
    super.key,
    required this.child,
    this.primaryColor = const Color(0xFF00F5FF),
    this.secondaryColor = const Color(0xFFFF00FF),
  });

  @override
  State<AnimatedCyberBackground> createState() =>
      _AnimatedCyberBackgroundState();
}

class _AnimatedCyberBackgroundState extends State<AnimatedCyberBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _gridController;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    _controller2 = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();

    _gridController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _gridController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient Background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0A0E27),
                const Color(0xFF1A1B3D),
                const Color(0xFF0A0E27),
              ],
            ),
          ),
        ),
        // Animated Grid
        AnimatedBuilder(
          animation: _gridController,
          builder: (context, child) {
            return CustomPaint(
              painter: CyberGridPainter(
                animation: _gridController.value,
                color: widget.primaryColor,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Floating Particles
        AnimatedBuilder(
          animation: Listenable.merge([_controller1, _controller2]),
          builder: (context, child) {
            return CustomPaint(
              painter: ParticlesPainter(
                animation1: _controller1.value,
                animation2: _controller2.value,
                primaryColor: widget.primaryColor,
                secondaryColor: widget.secondaryColor,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Content
        widget.child,
      ],
    );
  }
}

class CyberGridPainter extends CustomPainter {
  final double animation;
  final Color color;

  CyberGridPainter({required this.animation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const gridSize = 50.0;
    final offset = animation * gridSize;

    // Draw vertical lines
    for (double x = -offset; x < size.width + gridSize; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // Draw horizontal lines
    for (double y = -offset; y < size.height + gridSize; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CyberGridPainter oldDelegate) => true;
}

class ParticlesPainter extends CustomPainter {
  final double animation1;
  final double animation2;
  final Color primaryColor;
  final Color secondaryColor;

  ParticlesPainter({
    required this.animation1,
    required this.animation2,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw particles
    for (int i = 0; i < 30; i++) {
      final x =
          (random.nextDouble() * size.width + animation1 * size.width * 0.5) %
              size.width;
      final y =
          (random.nextDouble() * size.height + animation2 * size.height * 0.3) %
              size.height;

      final color = i % 2 == 0 ? primaryColor : secondaryColor;
      paint.color = color.withOpacity(0.3);

      // Draw glow
      final glowPaint = Paint()
        ..color = color.withOpacity(0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

      canvas.drawCircle(Offset(x, y), 8, glowPaint);
      canvas.drawCircle(Offset(x, y), 3, paint);

      // Draw connecting lines
      if (i > 0 && i % 3 == 0) {
        final prevX =
            (random.nextDouble() * size.width + animation1 * size.width * 0.5) %
                size.width;
        final prevY = (random.nextDouble() * size.height +
                animation2 * size.height * 0.3) %
            size.height;

        final linePaint = Paint()
          ..color = color.withOpacity(0.2)
          ..strokeWidth = 1;

        canvas.drawLine(Offset(x, y), Offset(prevX, prevY), linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(ParticlesPainter oldDelegate) => true;
}
