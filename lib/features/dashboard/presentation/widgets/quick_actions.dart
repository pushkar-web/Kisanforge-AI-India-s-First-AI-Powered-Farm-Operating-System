/// KisanForge AI - Quick Actions Widget
/// Modern card-based quick actions

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback? onScanCrop;
  final VoidCallback? onCheckPrices;
  final VoidCallback? onGetAdvice;
  final VoidCallback? onApplyLoan;
  final VoidCallback? onAIChat;
  final Function(String)? onActionTap;

  const QuickActions({
    super.key,
    this.onScanCrop,
    this.onCheckPrices,
    this.onGetAdvice,
    this.onApplyLoan,
    this.onAIChat,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.flash_on_rounded,
                  color: AppTheme.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.slate800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildActionButton(
                context,
                icon: Icons.camera_alt_rounded,
                label: 'Scan',
                sublabel: 'Crop',
                color: const Color(0xFF10B981),
                onTap: onScanCrop,
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                context,
                icon: Icons.trending_up_rounded,
                label: 'Check',
                sublabel: 'Prices',
                color: const Color(0xFFF59E0B),
                onTap: onCheckPrices,
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                context,
                icon: Icons.lightbulb_rounded,
                label: 'Get',
                sublabel: 'Advice',
                color: const Color(0xFF3B82F6),
                onTap: onGetAdvice,
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                context,
                icon: Icons.account_balance_rounded,
                label: 'Apply',
                sublabel: 'Loan',
                color: const Color(0xFF8B5CF6),
                onTap: onApplyLoan,
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                context,
                icon: Icons.smart_toy_rounded,
                label: 'AI',
                sublabel: 'Chat',
                color: const Color(0xFF22C55E),
                isPrimary: true,
                onTap: onAIChat,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String sublabel,
    required Color color,
    bool isPrimary = false,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: isPrimary
                ? LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isPrimary ? null : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isPrimary
                      ? Colors.white.withOpacity(0.2)
                      : color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isPrimary ? Colors.white : color,
                  size: 22,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  color: isPrimary ? Colors.white : AppTheme.slate700,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                sublabel,
                style: TextStyle(
                  color: isPrimary ? Colors.white70 : AppTheme.slate500,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
