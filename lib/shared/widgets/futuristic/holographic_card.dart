/// KisanForge AI - Holographic Card Widget
/// Advanced card with animated holographic border effect

import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../core/theme/futuristic_theme.dart';

class HolographicCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double borderWidth;
  final bool animate;
  final Duration animationDuration;
  final VoidCallback? onTap;
  final Color backgroundColor;

  const HolographicCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.borderWidth = 2,
    this.animate = true,
    this.animationDuration = const Duration(seconds: 3),
    this.onTap,
    this.backgroundColor = FuturisticColors.darkCard,
  });

  @override
  State<HolographicCard> createState() => _HolographicCardState();
}

class _HolographicCardState extends State<HolographicCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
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
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            margin: widget.margin,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: [
                BoxShadow(
                  color: _getAnimatedColor().withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: CustomPaint(
              painter: HolographicBorderPainter(
                progress: _controller.value,
                borderRadius: widget.borderRadius,
                borderWidth: widget.borderWidth,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    padding: widget.padding ?? const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.backgroundColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getAnimatedColor() {
    final colors = FuturisticColors.holographicGradientColors;
    final index = (_controller.value * colors.length).floor() % colors.length;
    return colors[index];
  }
}

class HolographicBorderPainter extends CustomPainter {
  final double progress;
  final double borderRadius;
  final double borderWidth;

  HolographicBorderPainter({
    required this.progress,
    required this.borderRadius,
    required this.borderWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    final paint = Paint()
      ..shader = SweepGradient(
        colors: [
          ...FuturisticColors.holographicGradientColors,
          FuturisticColors.holographicGradientColors.first,
        ],
        transform: GradientRotation(progress * 2 * math.pi),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant HolographicBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Static Gradient Border Card (non-animated)
class GradientBorderCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double borderWidth;
  final Gradient borderGradient;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const GradientBorderCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.borderWidth = 2,
    this.borderGradient = FuturisticGradients.primaryGlow,
    this.backgroundColor = FuturisticColors.darkCard,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: borderGradient,
          boxShadow: [
            BoxShadow(
              color: FuturisticColors.neonGreen.withOpacity(0.2),
              blurRadius: 15,
              spreadRadius: -3,
            ),
          ],
        ),
        child: Container(
          margin: EdgeInsets.all(borderWidth),
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius - borderWidth),
          ),
          child: child,
        ),
      ),
    );
  }
}
