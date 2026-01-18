/// KisanForge AI - Inventory Screen
/// Farm inventory management for seeds, fertilizers, pesticides

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/inventory_item.dart';

/// Inventory state provider
final inventoryProvider = StateNotifierProvider<InventoryNotifier, InventoryState>((ref) {
  return InventoryNotifier();
});

class InventoryState {
  final bool isLoading;
  final List<InventoryItem> items;
  final InventoryCategory? selectedCategory;
  final String searchQuery;

  const InventoryState({
    this.isLoading = false,
    this.items = const [],
    this.selectedCategory,
    this.searchQuery = '',
  });

  InventoryState copyWith({
    bool? isLoading,
    List<InventoryItem>? items,
    InventoryCategory? selectedCategory,
    String? searchQuery,
  }) {
    return InventoryState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      selectedCategory: selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<InventoryItem> get filteredItems {
    var filtered = items;
    if (selectedCategory != null) {
      filtered = filtered.where((i) => i.category == selectedCategory).toList();
    }
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((i) =>
          i.name.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    }
    return filtered;
  }

  List<InventoryItem> get lowStockItems =>
      items.where((i) => i.isLowStock).toList();

  List<InventoryItem> get expiringItems =>
      items.where((i) => i.isExpiringSoon || i.isExpired).toList();

  double get totalInventoryValue =>
      items.fold(0, (sum, item) => sum + item.totalValue);
}

class InventoryNotifier extends StateNotifier<InventoryState> {
  InventoryNotifier() : super(const InventoryState()) {
    loadItems();
  }

  final _uuid = const Uuid();

  Future<void> loadItems() async {
    state = state.copyWith(isLoading: true);
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockItems = _generateMockItems();
    
    state = state.copyWith(
      isLoading: false,
      items: mockItems,
    );
  }

  void setCategory(InventoryCategory? category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> addItem(InventoryItem item) async {
    state = state.copyWith(items: [...state.items, item]);
  }

  Future<void> updateQuantity(String itemId, double newQuantity) async {
    final items = state.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(quantity: newQuantity, updatedAt: DateTime.now());
      }
      return item;
    }).toList();
    
    state = state.copyWith(items: items);
  }

  List<InventoryItem> _generateMockItems() {
    final now = DateTime.now();
    return [
      InventoryItem(
        id: _uuid.v4(),
        farmId: 'farm1',
        name: 'Cotton Seeds BT-2',
        nameLocal: 'कापूस बियाणे BT-2',
        category: InventoryCategory.seeds,
        quantity: 50,
        unit: 'kg',
        minStockLevel: 20,
        purchasePrice: 850,
        purchaseDate: now.subtract(const Duration(days: 30)),
        expiryDate: now.add(const Duration(days: 180)),
        supplier: 'Mahyco Seeds',
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      InventoryItem(
        id: _uuid.v4(),
        farmId: 'farm1',
        name: 'DAP Fertilizer',
        nameLocal: 'डीएपी खत',
        category: InventoryCategory.fertilizer,
        quantity: 200,
        unit: 'kg',
        minStockLevel: 100,
        purchasePrice: 25,
        purchaseDate: now.subtract(const Duration(days: 15)),
        supplier: 'IFFCO',
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      InventoryItem(
        id: _uuid.v4(),
        farmId: 'farm1',
        name: 'Urea',
        nameLocal: 'युरिया',
        category: InventoryCategory.fertilizer,
        quantity: 80,
        unit: 'kg',
        minStockLevel: 100,
        purchasePrice: 22,
        purchaseDate: now.subtract(const Duration(days: 10)),
        supplier: 'NFL',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      InventoryItem(
        id: _uuid.v4(),
        farmId: 'farm1',
        name: 'Imidacloprid 17.8% SL',
        nameLocal: 'इमिडाक्लोप्रिड',
        category: InventoryCategory.pesticide,
        quantity: 2,
        unit: 'L',
        minStockLevel: 5,
        purchasePrice: 850,
        purchaseDate: now.subtract(const Duration(days: 20)),
        expiryDate: now.add(const Duration(days: 25)),
        supplier: 'Bayer',
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      InventoryItem(
        id: _uuid.v4(),
        farmId: 'farm1',
        name: 'Roundup Herbicide',
        nameLocal: 'राउंडअप तणनाशक',
        category: InventoryCategory.herbicide,
        quantity: 5,
        unit: 'L',
        minStockLevel: 3,
        purchasePrice: 450,
        purchaseDate: now.subtract(const Duration(days: 45)),
        expiryDate: now.add(const Duration(days: 120)),
        supplier: 'Monsanto',
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      InventoryItem(
        id: _uuid.v4(),
        farmId: 'farm1',
        name: 'Diesel',
        nameLocal: 'डीझेल',
        category: InventoryCategory.fuel,
        quantity: 50,
        unit: 'L',
        minStockLevel: 20,
        purchasePrice: 95,
        purchaseDate: now.subtract(const Duration(days: 5)),
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }
}

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(inventoryProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.teal[400]!,
                      Colors.teal[600]!,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.inventory_2_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Farm Inventory',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'शेती साठा',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Quick Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.warning_amber_rounded,
                      iconColor: Colors.orange,
                      label: 'Low Stock',
                      value: '${state.lowStockItems.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.timer_outlined,
                      iconColor: Colors.red,
                      label: 'Expiring',
                      value: '${state.expiringItems.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.currency_rupee,
                      iconColor: AppTheme.primaryGreen,
                      label: 'Value',
                      value: '₹${_formatCurrency(state.totalInventoryValue)}',
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Alerts
          if (state.lowStockItems.isNotEmpty || state.expiringItems.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildAlertsCard(state),
              ),
            ),

          // Category Filter
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  _buildCategoryChip(
                    ref,
                    label: 'All',
                    icon: Icons.dashboard_rounded,
                    isSelected: state.selectedCategory == null,
                    onTap: () => ref.read(inventoryProvider.notifier).setCategory(null),
                  ),
                  ...InventoryCategory.values.map((cat) => _buildCategoryChip(
                    ref,
                    label: cat.displayName,
                    icon: _getCategoryIcon(cat),
                    isSelected: state.selectedCategory == cat,
                    onTap: () => ref.read(inventoryProvider.notifier).setCategory(cat),
                  )),
                ],
              ),
            ),
          ),

          // Items List
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Inventory Items',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.slate800,
                    ),
                  ),
                  Text(
                    '${state.filteredItems.length} items',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.slate500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = state.filteredItems[index];
                return _buildInventoryCard(context, ref, item);
              },
              childCount: state.filteredItems.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Item',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.slate800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.slate500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsCard(InventoryState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orange),
              const SizedBox(width: 8),
              Text(
                'Attention Required',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppTheme.slate800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (state.lowStockItems.isNotEmpty)
            Text(
              '• ${state.lowStockItems.length} items running low on stock',
              style: TextStyle(fontSize: 13, color: AppTheme.slate700),
            ),
          if (state.expiringItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '• ${state.expiringItems.length} items expiring soon',
                style: TextStyle(fontSize: 13, color: AppTheme.slate700),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    WidgetRef ref, {
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.teal : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? Colors.teal : AppTheme.slate200,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppTheme.slate600),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.slate700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryCard(BuildContext context, WidgetRef ref, InventoryItem item) {
    final isLowStock = item.isLowStock;
    final isExpiring = item.isExpiringSoon || item.isExpired;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isExpiring
            ? Border.all(color: Colors.red.withOpacity(0.3), width: 2)
            : isLowStock
                ? Border.all(color: Colors.orange.withOpacity(0.3), width: 2)
                : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Category Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _getCategoryColor(item.category).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                item.category.icon,
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.slate800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${item.quantity} ${item.unit}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isLowStock ? Colors.orange : AppTheme.primaryGreen,
                      ),
                    ),
                    if (item.minStockLevel != null)
                      Text(
                        ' / ${item.minStockLevel} min',
                        style: TextStyle(fontSize: 12, color: AppTheme.slate500),
                      ),
                  ],
                ),
                if (item.expiryDate != null)
                  Text(
                    isExpiring
                        ? 'Expires: ${DateFormat('MMM d').format(item.expiryDate!)}'
                        : 'Valid till: ${DateFormat('MMM d').format(item.expiryDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isExpiring ? Colors.red : AppTheme.slate500,
                    ),
                  ),
              ],
            ),
          ),
          // Value and Arrow
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${_formatCurrency(item.totalValue)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.slate800,
                ),
              ),
              const SizedBox(height: 4),
              Icon(Icons.chevron_right, color: AppTheme.slate400),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(InventoryCategory category) {
    switch (category) {
      case InventoryCategory.seeds:
        return Icons.grass_rounded;
      case InventoryCategory.fertilizer:
        return Icons.science_rounded;
      case InventoryCategory.pesticide:
        return Icons.bug_report_rounded;
      case InventoryCategory.herbicide:
        return Icons.eco_rounded;
      case InventoryCategory.fungicide:
        return Icons.local_florist_rounded;
      case InventoryCategory.tools:
        return Icons.build_rounded;
      case InventoryCategory.equipment:
        return Icons.agriculture_rounded;
      case InventoryCategory.fuel:
        return Icons.local_gas_station_rounded;
      case InventoryCategory.packaging:
        return Icons.inventory_2_rounded;
      case InventoryCategory.other:
        return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(InventoryCategory category) {
    switch (category) {
      case InventoryCategory.seeds:
        return Colors.green;
      case InventoryCategory.fertilizer:
        return Colors.blue;
      case InventoryCategory.pesticide:
        return Colors.orange;
      case InventoryCategory.herbicide:
        return Colors.teal;
      case InventoryCategory.fungicide:
        return Colors.purple;
      case InventoryCategory.fuel:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}
