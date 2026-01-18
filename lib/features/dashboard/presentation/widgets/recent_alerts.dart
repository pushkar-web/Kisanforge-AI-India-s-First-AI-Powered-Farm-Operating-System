/// KisanForge AI - Recent Alerts Widget

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class RecentAlerts extends StatelessWidget {
  final List<dynamic>? alerts;
  final bool isLoading;
  final Function(dynamic)? onAlertTap;
  final Function(String)? onMarkComplete;
  final VoidCallback? onTap;

  const RecentAlerts({
    super.key,
    this.alerts,
    this.isLoading = false,
    this.onAlertTap,
    this.onMarkComplete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Alerts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                TextButton(
                  onPressed: onTap,
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildAlertItem(
              context,
              'Pest Warning',
              'High aphid activity detected in wheat field',
              AppTheme.warningOrange,
              Icons.bug_report,
            ),
            const SizedBox(height: 8),
            _buildAlertItem(
              context,
              'Weather Alert',
              'Heavy rain expected in next 48 hours',
              AppTheme.infoBlue,
              Icons.cloud,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(
    BuildContext context,
    String title,
    String message,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
