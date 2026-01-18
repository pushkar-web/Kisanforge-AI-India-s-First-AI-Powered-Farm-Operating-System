/// KisanForge AI - Animated Cyber Stats
/// Futuristic stat display with animated counters and glow effects

import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/futuristic_theme.dart';
import 'glass_container.dart';

class CyberStatCard extends StatefulWidget {
  final String title;
  final String titleLocal;
  final double value;
  final String unit;
  final IconData icon;
  final Color color;
  final bool isLoading;
  final VoidCallback? onTap;
  final double? previousValue;
  final bool showTrend;
  final bool animate;

  const CyberStatCard({
    super.key,
    required this.title,
    this.titleLocal = '',
    required this.value,
    this.unit = '',
    required this.icon,
    this.color = FuturisticColors.neonGreen,
    this.isLoading = false,
    this.onTap,
    this.previousValue,
    this.showTrend = true,
    this.animate = true,
  });

  @override
  State<CyberStatCard> createState() => _CyberStatCardState();
}

class _CyberStatCardState extends State<CyberStatCard>
    with TickerProviderStateMixin {
  late AnimationController _valueController;
  late AnimationController _pulseController;
  late Animation<double> _valueAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _valueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _valueAnimation = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _valueController, curve: Curves.easeOutExpo),
    );

    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.animate && !widget.isLoading) {
      _valueController.forward();
    }
  }

  @override
  void didUpdateWidget(CyberStatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !widget.isLoading) {
      _valueAnimation = Tween<double>(
        begin: oldWidget.value,
        end: widget.value,
      ).animate(
        CurvedAnimation(parent: _valueController, curve: Curves.easeOutExpo),
      );
      _valueController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_valueController, _pulseController]),
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.2 * _pulseAnimation.value),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: GlassContainer(
              glowColor: widget.color,
              glowIntensity: 0.2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header row with icon and trend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Icon with glow
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: widget.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: widget.color.withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.icon,
                          color: widget.color,
                          size: 22,
                        ),
                      ),
                      // Trend indicator
                      if (widget.showTrend && widget.previousValue != null)
                        _buildTrendIndicator(),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Value display
                  if (widget.isLoading)
                    _buildLoadingIndicator()
                  else
                    _buildValueDisplay(),

                  const SizedBox(height: 8),

                  // Title
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (widget.titleLocal.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.titleLocal,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildValueDisplay() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          _formatValue(_valueAnimation.value),
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'RobotoMono',
            shadows: [
              Shadow(
                color: widget.color.withOpacity(0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        if (widget.unit.isNotEmpty) ...[
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              widget.unit,
              style: TextStyle(
                color: widget.color.withOpacity(0.8),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTrendIndicator() {
    final trend = widget.value - (widget.previousValue ?? 0);
    final isPositive = trend >= 0;
    final trendPercent =
        widget.previousValue != null && widget.previousValue! > 0
            ? ((trend / widget.previousValue!) * 100).abs()
            : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isPositive
                ? FuturisticColors.statusHealthy
                : FuturisticColors.statusCritical)
            .withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isPositive
                  ? FuturisticColors.statusHealthy
                  : FuturisticColors.statusCritical)
              .withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            color: isPositive
                ? FuturisticColors.statusHealthy
                : FuturisticColors.statusCritical,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            '${trendPercent.toStringAsFixed(1)}%',
            style: TextStyle(
              color: isPositive
                  ? FuturisticColors.statusHealthy
                  : FuturisticColors.statusCritical,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Row(
      children: List.generate(4, (index) {
        return AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final delay = index * 0.2;
            final progress = (_pulseController.value + delay) % 1.0;
            return Container(
              width: 20,
              height: 28,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1 + progress * 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          },
        );
      }),
    );
  }

  String _formatValue(double value) {
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(1)}L';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    } else if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }
}

/// Circular progress indicator with cyber styling
class CyberProgressRing extends StatefulWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color backgroundColor;
  final Widget? center;
  final bool animate;
  final String? label;

  const CyberProgressRing({
    super.key,
    required this.progress,
    this.size = 100,
    this.strokeWidth = 8,
    this.color = FuturisticColors.neonGreen,
    this.backgroundColor = FuturisticColors.darkElevated,
    this.center,
    this.animate = true,
    this.label,
  });

  @override
  State<CyberProgressRing> createState() => _CyberProgressRingState();
}

class _CyberProgressRingState extends State<CyberProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _progressAnimation = Tween<double>(begin: 0, end: widget.progress).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo),
    );

    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(CyberProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.progress,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _progressAnimation,
          builder: (context, child) {
            return CustomPaint(
              size: Size(widget.size, widget.size),
              painter: CyberRingPainter(
                progress: _progressAnimation.value,
                strokeWidth: widget.strokeWidth,
                color: widget.color,
                backgroundColor: widget.backgroundColor,
              ),
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: Center(
                  child: widget.center ??
                      Text(
                        '${(_progressAnimation.value * 100).round()}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: widget.size * 0.2,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'RobotoMono',
                        ),
                      ),
                ),
              ),
            );
          },
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.label!,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}

class CyberRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  final Color backgroundColor;

  CyberRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background ring
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc with gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [
          color.withOpacity(0.5),
          color,
          color,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      progressPaint,
    );

    // Glow effect at the end
    if (progress > 0) {
      final endAngle = -math.pi / 2 + progress * 2 * math.pi;
      final endPoint = Offset(
        center.dx + radius * math.cos(endAngle),
        center.dy + radius * math.sin(endAngle),
      );

      final glowPaint = Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawCircle(endPoint, strokeWidth / 2, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CyberRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
