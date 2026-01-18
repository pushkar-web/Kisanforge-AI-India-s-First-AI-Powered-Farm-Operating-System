/// KisanForge AI - Pulse Icon Widget
/// Animated icon with pulsing glow effect for status indicators

import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/futuristic_theme.dart';

class PulseIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double glowRadius;
  final Duration duration;
  final bool isPulsing;

  const PulseIcon({
    super.key,
    required this.icon,
    this.color = FuturisticColors.neonGreen,
    this.size = 24,
    this.glowRadius = 20,
    this.duration = const Duration(milliseconds: 1500),
    this.isPulsing = true,
  });

  @override
  State<PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<PulseIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    if (widget.isPulsing) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PulseIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPulsing != widget.isPulsing) {
      if (widget.isPulsing) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    }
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
        final glowIntensity = 0.3 + (_controller.value * 0.4);
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(glowIntensity),
                blurRadius: widget.glowRadius * _controller.value,
                spreadRadius: widget.glowRadius * 0.2 * _controller.value,
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            color: widget.color,
            size: widget.size,
          ),
        );
      },
    );
  }
}

/// Status badge with animated border
class CyberStatusBadge extends StatefulWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool animate;
  final double? width;

  const CyberStatusBadge({
    super.key,
    required this.label,
    this.color = FuturisticColors.neonGreen,
    this.icon,
    this.animate = true,
    this.width,
  });

  @override
  State<CyberStatusBadge> createState() => _CyberStatusBadgeState();
}

class _CyberStatusBadgeState extends State<CyberStatusBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    if (widget.animate) {
      _controller.repeat();
    }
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
        return Container(
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.color.withOpacity(0.5 + _controller.value * 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.2 * _controller.value),
                blurRadius: 10,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: widget.color, size: 14),
                const SizedBox(width: 6),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Data flow indicator with animated line
class DataFlowIndicator extends StatefulWidget {
  final Color color;
  final double width;
  final double height;
  final bool isActive;

  const DataFlowIndicator({
    super.key,
    this.color = FuturisticColors.neonCyan,
    this.width = 100,
    this.height = 4,
    this.isActive = true,
  });

  @override
  State<DataFlowIndicator> createState() => _DataFlowIndicatorState();
}

class _DataFlowIndicatorState extends State<DataFlowIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(DataFlowIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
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
          size: Size(widget.width, widget.height),
          painter: DataFlowPainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class DataFlowPainter extends CustomPainter {
  final double progress;
  final Color color;

  DataFlowPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background line
    final bgPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      bgPaint,
    );

    // Animated glow segment
    final segmentWidth = size.width * 0.3;
    final startX = (progress * (size.width + segmentWidth)) - segmentWidth;

    final glowPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          color.withOpacity(0.8),
          color,
          color.withOpacity(0.8),
          Colors.transparent,
        ],
        stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
      ).createShader(Rect.fromLTWH(startX, 0, segmentWidth, size.height))
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(startX.clamp(0, size.width), size.height / 2),
      Offset((startX + segmentWidth).clamp(0, size.width), size.height / 2),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant DataFlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Hexagon shaped status indicator
class HexagonIndicator extends StatelessWidget {
  final double size;
  final Color color;
  final Widget? child;
  final bool hasGlow;

  const HexagonIndicator({
    super.key,
    this.size = 60,
    this.color = FuturisticColors.neonGreen,
    this.child,
    this.hasGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        boxShadow: hasGlow
            ? [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: HexagonPainter(color: color),
        child: Center(child: child),
      ),
    );
  }
}

class HexagonPainter extends CustomPainter {
  final Color color;

  HexagonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 2;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    // Fill
    final fillPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Border
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant HexagonPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
