import 'package:flutter/material.dart';

class HolographicCard extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double elevation;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  const HolographicCard({
    super.key,
    required this.child,
    this.glowColor = const Color(0xFF00F5FF),
    this.elevation = 8,
    this.padding,
    this.onTap,
  });

  @override
  State<HolographicCard> createState() => _HolographicCardState();
}

class _HolographicCardState extends State<HolographicCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _shimmerAnimation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _shimmerAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                  widget.glowColor.withOpacity(0.1),
                ],
                stops: [
                  0.0,
                  _shimmerAnimation.value.clamp(0.0, 1.0),
                  1.0,
                ],
              ),
              border: Border.all(
                color: widget.glowColor.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.glowColor.withOpacity(0.3),
                  blurRadius: widget.elevation * 2,
                  spreadRadius: widget.elevation / 2,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: widget.elevation,
                  offset: Offset(0, widget.elevation / 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Shimmer effect
                  Positioned(
                    left: _shimmerAnimation.value * 200,
                    top: -50,
                    child: Transform.rotate(
                      angle: 0.5,
                      child: Container(
                        width: 50,
                        height: 300,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              widget.glowColor.withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: widget.padding ?? const EdgeInsets.all(16),
                    child: widget.child,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
