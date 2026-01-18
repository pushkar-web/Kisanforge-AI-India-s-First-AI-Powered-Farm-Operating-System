/// KisanForge AI - Diagnosis History List Widget

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class DiagnosisHistoryList extends StatelessWidget {
  final ScrollController? scrollController;
  final List<dynamic>? history;
  final Function(String)? onItemTap;

  const DiagnosisHistoryList({
    super.key, 
    this.scrollController,
    this.history,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    // Mock history data if not provided
    final historyData = history ?? [
      {
        'crop': 'Wheat',
        'disease': 'Leaf Rust',
        'date': 'Jan 10, 2026',
        'severity': 'Medium',
      },
      {
        'crop': 'Cotton',
        'disease': 'Aphid Infestation',
        'date': 'Jan 8, 2026',
        'severity': 'Low',
      },
      {
        'crop': 'Rice',
        'disease': 'Healthy',
        'date': 'Jan 5, 2026',
        'severity': 'None',
      },
    ];

    if (historyData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: AppTheme.textHint),
            const SizedBox(height: 16),
            Text(
              'No diagnosis history',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: historyData.length,
      itemBuilder: (context, index) {
        final item = historyData[index];
        return _buildHistoryCard(context, item is Map<String, dynamic> ? item : {'id': index.toString(), ...?(item as Map?)});
      },
    );
  }

  Widget _buildHistoryCard(BuildContext context, Map<String, dynamic> item) {
    Color severityColor;
    switch (item['severity']) {
      case 'High':
        severityColor = AppTheme.errorRed;
        break;
      case 'Medium':
        severityColor = AppTheme.warningOrange;
        break;
      case 'Low':
        severityColor = AppTheme.warningYellow;
        break;
      default:
        severityColor = AppTheme.successGreen;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => onItemTap?.call(item['id']?.toString() ?? ''),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: severityColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.eco, color: severityColor),
        ),
        title: Text(
          item['crop'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(item['disease'] ?? ''),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              item['date'] ?? '',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: severityColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                item['severity'] ?? '',
                style: TextStyle(
                  color: severityColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
