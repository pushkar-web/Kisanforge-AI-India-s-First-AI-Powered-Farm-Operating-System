/// KisanForge AI - Crop Selector Sheet Widget

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class CropSelectorSheet extends StatelessWidget {
  const CropSelectorSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final crops = [
      {'name': 'Wheat', 'icon': '🌾'},
      {'name': 'Rice', 'icon': '🌾'},
      {'name': 'Cotton', 'icon': '🌿'},
      {'name': 'Sugarcane', 'icon': '🎋'},
      {'name': 'Maize', 'icon': '🌽'},
      {'name': 'Soybean', 'icon': '🫘'},
      {'name': 'Tomato', 'icon': '🍅'},
      {'name': 'Potato', 'icon': '🥔'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textHint,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Select Crop',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: crops.length,
            itemBuilder: (context, index) {
              final crop = crops[index];
              return GestureDetector(
                onTap: () => Navigator.pop(context, crop['name']),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        crop['icon']!,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      crop['name']!,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
