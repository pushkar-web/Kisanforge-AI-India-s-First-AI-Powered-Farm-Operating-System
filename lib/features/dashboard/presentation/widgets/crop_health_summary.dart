/// KisanForge AI - Crop Health Summary Widget

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class CropHealthSummary extends StatelessWidget {
  final List<dynamic>? healthRecords;
  final bool isLoading;
  final Function(String)? onViewDetails;
  final VoidCallback? onTap;

  const CropHealthSummary({
    super.key, 
    this.healthRecords,
    this.isLoading = false,
    this.onViewDetails,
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
                  'Crop Health',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Good',
                    style: TextStyle(
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildHealthIndicator(
                context, 'Wheat', 0.85, AppTheme.successGreen),
            const SizedBox(height: 8),
            _buildHealthIndicator(context, 'Rice', 0.72, AppTheme.primaryGreen),
            const SizedBox(height: 8),
            _buildHealthIndicator(
                context, 'Cotton', 0.60, AppTheme.warningOrange),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthIndicator(
      BuildContext context, String crop, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(crop, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toInt()}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
