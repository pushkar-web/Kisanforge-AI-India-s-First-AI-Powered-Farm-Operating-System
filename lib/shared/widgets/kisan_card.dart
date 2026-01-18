/// KisanForge AI - Kisan Card Widget
/// Modern reusable card component with elegant styling

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class KisanCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double borderRadius;
  final bool hasShadow;
  final Border? border;

  const KisanCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.gradient,
    this.onTap,
    this.borderRadius = 20,
    this.hasShadow = true,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      padding: padding ?? const EdgeInsets.all(18),
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Colors.white) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: hasShadow ? AppTheme.softShadow : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: card,
        ),
      );
    }

    return card;
  }
}

/// Stat Card - for displaying key metrics
class KisanStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final String? trend;
  final String? trendValue;
  final VoidCallback? onTap;

  const KisanStatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.color = AppTheme.primaryGreen,
    this.trend,
    this.trendValue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KisanCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (trend != null && trendValue != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: trend == 'up'
                        ? AppTheme.successGreen.withOpacity(0.1)
                        : AppTheme.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trend == 'up'
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 12,
                        color: trend == 'up'
                            ? AppTheme.successGreen
                            : AppTheme.errorRed,
                      ),
                      Text(
                        trendValue!,
                        style: TextStyle(
                          fontSize: 11,
                          color: trend == 'up'
                              ? AppTheme.successGreen
                              : AppTheme.errorRed,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textHint,
                    fontSize: 10,
                  ),
            ),
        ],
      ),
    );
  }
}

/// Info Card - for displaying information with icon
class KisanInfoCard extends StatelessWidget {
  final String title;
  final String? titleLocal;
  final String description;
  final IconData icon;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onTap;

  const KisanInfoCard({
    super.key,
    required this.title,
    this.titleLocal,
    required this.description,
    required this.icon,
    this.color = AppTheme.primaryGreen,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KisanCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (titleLocal != null)
                  Text(
                    titleLocal!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Alert Card - for displaying alerts and warnings
class KisanAlertCard extends StatelessWidget {
  final String title;
  final String message;
  final String? messageLocal;
  final String severity; // 'high', 'medium', 'low', 'info'
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;
  final String? actionLabel;

  const KisanAlertCard({
    super.key,
    required this.title,
    required this.message,
    this.messageLocal,
    this.severity = 'medium',
    this.onDismiss,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getSeverityColor();
    final icon = _getSeverityIcon();

    return KisanCard(
      color: color.withOpacity(0.05),
      border: Border.all(color: color.withOpacity(0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onDismiss,
                  color: AppTheme.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message),
          if (messageLocal != null)
            Text(
              messageLocal!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: color),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }

  Color _getSeverityColor() {
    switch (severity) {
      case 'high':
        return AppTheme.errorRed;
      case 'medium':
        return AppTheme.warningOrange;
      case 'low':
        return AppTheme.harvestGold;
      default:
        return AppTheme.waterBlue;
    }
  }

  IconData _getSeverityIcon() {
    switch (severity) {
      case 'high':
        return Icons.warning_amber;
      case 'medium':
        return Icons.info_outline;
      case 'low':
        return Icons.lightbulb_outline;
      default:
        return Icons.info_outline;
    }
  }
}
