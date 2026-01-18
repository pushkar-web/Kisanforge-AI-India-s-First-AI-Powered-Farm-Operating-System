/// KisanForge AI - Expandable FAB Menu
/// A collapsible floating action button menu widget

import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../core/theme/app_theme.dart';

/// Individual menu item for the expandable FAB
class FabMenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final Gradient? gradient;

  const FabMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.gradient,
  });
}

/// Expandable Floating Action Button Menu
class ExpandableFabMenu extends StatefulWidget {
  final List<FabMenuItem> items;
  final Color? mainButtonColor;
  final IconData? mainButtonIcon;
  final IconData? closeIcon;

  const ExpandableFabMenu({
    super.key,
    required this.items,
    this.mainButtonColor,
    this.mainButtonIcon,
    this.closeIcon,
  });

  @override
  State<ExpandableFabMenu> createState() => _ExpandableFabMenuState();
}

class _ExpandableFabMenuState extends State<ExpandableFabMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Expanded menu items
        ..._buildExpandedItems(),
        
        // Main toggle button
        _buildMainButton(),
      ],
    );
  }

  List<Widget> _buildExpandedItems() {
    if (!_isExpanded && _controller.value == 0) {
      return [];
    }
    
    final List<Widget> items = [];
    final itemCount = widget.items.length;
    
    for (int i = itemCount - 1; i >= 0; i--) {
      final item = widget.items[i];
      // Calculate safe interval bounds
      final startInterval = (i / (itemCount + 1)).clamp(0.0, 0.8);
      final endInterval = ((i + 1) / (itemCount + 1) + 0.3).clamp(startInterval + 0.1, 1.0);
      
      items.add(
        AnimatedBuilder(
          animation: _expandAnimation,
          builder: (context, child) {
            final itemAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _controller,
                curve: Interval(
                  startInterval,
                  endInterval,
                  curve: Curves.easeOut,
                ),
              ),
            );
            
            return Opacity(
              opacity: itemAnimation.value.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - itemAnimation.value)),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildMenuItem(item),
          ),
        ),
      );
    }
    
    return items;
  }

  Widget _buildMenuItem(FabMenuItem item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label
        if (_isExpanded)
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              item.label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        
        // FAB button
        GestureDetector(
          onTap: () {
            _toggle();
            item.onTap();
          },
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: item.gradient,
              color: item.gradient == null ? (item.color ?? AppTheme.primaryGreen) : null,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: (item.color ?? AppTheme.primaryGreen).withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              item.icon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainButton() {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _expandAnimation,
        builder: (context, child) {
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.mainButtonColor ?? AppTheme.primaryGreen,
                  (widget.mainButtonColor ?? AppTheme.primaryGreen).withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (widget.mainButtonColor ?? AppTheme.primaryGreen).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Transform.rotate(
              angle: _expandAnimation.value * math.pi * 0.75,
              child: Icon(
                _isExpanded
                    ? (widget.closeIcon ?? Icons.close)
                    : (widget.mainButtonIcon ?? Icons.add),
                color: Colors.white,
                size: 28,
              ),
            ),
          );
        },
      ),
    );
  }
}
