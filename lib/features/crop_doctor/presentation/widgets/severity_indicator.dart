/// KisanForge AI - Severity Indicator Widget

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SeverityIndicator extends StatelessWidget {
  final String severity;
  final double? percentage;
  final double? confidence;
  final String? category;

  const SeverityIndicator({
    super.key,
    required this.severity,
    this.percentage,
    this.confidence,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (severity.toLowerCase()) {
      case 'critical':
      case 'high':
        color = AppTheme.errorRed;
        label = 'High Severity';
        break;
      case 'medium':
      case 'moderate':
        color = AppTheme.warningOrange;
        label = 'Medium Severity';
        break;
      case 'low':
        color = AppTheme.warningYellow;
        label = 'Low Severity';
        break;
      default:
        color = AppTheme.successGreen;
        label = 'Healthy';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            _getIcon(),
            color: color,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (percentage != null || confidence != null) ...[
            const SizedBox(height: 8),
            Text(
              '${((confidence ?? percentage)! * 100).toStringAsFixed(0)}% Confidence',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
          if (category != null) ...[
            const SizedBox(height: 4),
            Text(
              category!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getIcon() {
    switch (severity.toLowerCase()) {
      case 'critical':
      case 'high':
        return Icons.error;
      case 'medium':
      case 'moderate':
        return Icons.warning;
      case 'low':
        return Icons.info;
      default:
        return Icons.check_circle;
    }
  }
}
