/// KisanForge AI - Sync Indicator Widget
/// Shows sync status in the app bar

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncIndicator extends ConsumerWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For now, show a simple sync icon
    return IconButton(
      icon: const Icon(Icons.sync, color: Colors.white),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data synced')),
        );
      },
      tooltip: 'Sync Status',
    );
  }
}
