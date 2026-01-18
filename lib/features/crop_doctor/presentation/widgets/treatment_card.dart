/// KisanForge AI - Treatment Card Widget

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class TreatmentCard extends StatelessWidget {
  final String? title;
  final String? description;
  final String? dosage;
  final String? timing;
  final IconData? icon;
  final dynamic treatment;
  final bool showLocalLanguage;

  const TreatmentCard({
    super.key,
    this.title,
    this.description,
    this.dosage,
    this.timing,
    this.icon,
    this.treatment,
    this.showLocalLanguage = false,
  });

  @override
  Widget build(BuildContext context) {
    // Extract values from treatment object or use direct properties
    final displayTitle = title ?? treatment?.name ?? treatment?.title ?? 'Treatment';
    final displayDescription = description ?? 
        (showLocalLanguage ? treatment?.descriptionLocal : treatment?.description) ?? 
        treatment?.description ?? 
        'Follow the recommended treatment plan.';
    final displayDosage = dosage ?? treatment?.dosage;
    final displayTiming = timing ?? treatment?.timing ?? treatment?.applicationTiming;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon ?? Icons.medical_services,
                  color: AppTheme.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  displayTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            displayDescription,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          if (displayDosage != null || displayTiming != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            if (displayDosage != null)
              Row(
                children: [
                  const Icon(Icons.science, size: 16, color: AppTheme.textHint),
                  const SizedBox(width: 8),
                  Text(
                    'Dosage: $displayDosage',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            if (displayTiming != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(Icons.schedule,
                        size: 16, color: AppTheme.textHint),
                    const SizedBox(width: 8),
                    Text(
                      'Timing: $displayTiming',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
