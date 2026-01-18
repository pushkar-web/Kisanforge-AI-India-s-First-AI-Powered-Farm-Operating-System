/// KisanForge AI - Market Screen
/// Marketplace with listings, bidding, and price predictions

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/voice_fab.dart';
import '../../../../shared/widgets/expandable_fab_menu.dart';
import '../providers/market_provider.dart';
import '../widgets/market_listing_card.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      ref.read(marketProvider.notifier).loadMarketData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(marketProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              'Market Mandi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.harvestGold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'बाजार मंडी',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.harvestGold,
                ),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.slate100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.slate600,
              dividerColor: Colors.transparent,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              padding: const EdgeInsets.all(4),
              tabs: const [
                Tab(
                  text: 'Buy',
                  icon: Icon(Icons.shopping_cart_outlined, size: 18),
                ),
                Tab(
                  text: 'My Listings',
                  icon: Icon(Icons.store_outlined, size: 18),
                ),
                Tab(
                  text: 'Prices',
                  icon: Icon(Icons.trending_up, size: 18),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppTheme.slate100,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon:
                  Icon(Icons.notifications_outlined, color: AppTheme.slate600),
              onPressed: () {
                // Show market notifications
              },
            ),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Buy Tab - All listings
          _buildBuyTab(state),

          // My Listings Tab
          _buildMyListingsTab(state),

          // Prices Tab
          _buildPricesTab(state),
        ],
      ),
      floatingActionButton: ExpandableFabMenu(
        mainButtonColor: AppTheme.primaryGreen,
        mainButtonIcon: Icons.add,
        items: [
          FabMenuItem(
            icon: Icons.mic,
            label: 'Voice Assistant',
            onTap: () {
              // Voice command functionality handled by VoiceFAB logic
            },
            color: AppTheme.primaryGreen,
          ),
          FabMenuItem(
            icon: Icons.add_business_rounded,
            label: 'Sell Crop',
            onTap: () => context.push('/market/create'),
            gradient: LinearGradient(
              colors: [
                AppTheme.harvestGold,
                AppTheme.harvestGold.withOpacity(0.85),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyTab(MarketState state) {
    return RefreshIndicator(
      color: AppTheme.primaryGreen,
      onRefresh: () async {
        await ref.read(marketProvider.notifier).loadMarketData();
      },
      child: CustomScrollView(
        slivers: [
          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppTheme.softShadow,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search crops, variety...',
                    hintStyle: TextStyle(color: AppTheme.slate400),
                    prefixIcon: Icon(Icons.search, color: AppTheme.slate400),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.tune, color: AppTheme.slate500),
                      onPressed: () {
                        _showFilterSheet();
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  onChanged: (value) {
                    ref.read(marketProvider.notifier).searchListings(value);
                  },
                ),
              ),
            ),
          ),

          // Crop Filter Chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CropFilterChips(
                selectedCrop: state.selectedCrop,
                onCropSelected: (crop) {
                  ref.read(marketProvider.notifier).filterByCrop(crop);
                },
              ),
            ),
          ),

          // Stats Row
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildStatChip(
                    icon: Icons.store,
                    label: '${state.activeListings.length} Active',
                  ),
                  const SizedBox(width: 12),
                  _buildStatChip(
                    icon: Icons.location_on,
                    label: '${state.nearbyCount} Nearby',
                  ),
                ],
              ),
            ),
          ),

          // Listings
          if (state.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.filteredListings.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState(
                'No listings found',
                'कोणतेही listing सापडले नाही',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final listing = state.filteredListings[index];
                  return MarketListingCard(
                    listing: listing,
                    onTap: () => context.push('/market/listing/${listing.id}'),
                    onBid: () => _showBidDialog(listing.id),
                  );
                }, childCount: state.filteredListings.length),
              ),
            ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 150)),
        ],
      ),
    );
  }

  Widget _buildMyListingsTab(MarketState state) {
    if (state.myListings.isEmpty) {
      return _buildEmptyState(
        'No listings yet',
        'तुमची कोणतीही listing नाही',
        actionLabel: 'Create First Listing',
        onAction: () => context.push('/market/create'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.myListings.length,
      itemBuilder: (context, index) {
        final listing = state.myListings[index];
        return MarketListingCard(
          listing: listing,
          isOwner: true,
          onTap: () => context.push('/market/listing/${listing.id}'),
          onEdit: () {
            // Edit listing
          },
        );
      },
    );
  }

  Widget _buildPricesTab(MarketState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Price prediction info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_graph, color: Colors.white, size: 32),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Price Predictions',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Based on market trends & historical data',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Select crop for prices
          Text(
            'Select Crop',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          CropFilterChips(
            selectedCrop: state.selectedCrop,
            onCropSelected: (crop) {
              ref.read(marketProvider.notifier).loadPricePrediction(crop);
            },
          ),
          const SizedBox(height: 24),

          // Price Chart
          if (state.pricePrediction != null) ...[
            PriceChart(prediction: state.pricePrediction!),
            const SizedBox(height: 16),

            // Price Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildPriceCard(
                    label: 'Current',
                    price: state.pricePrediction!.currentMarketPrice,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPriceCard(
                    label: '7 Days',
                    price: state.pricePrediction!.predictedPrice7Days,
                    color: AppTheme.primaryGreen,
                    trend: state.pricePrediction!.trend,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPriceCard(
                    label: '30 Days',
                    price: state.pricePrediction!.predictedPrice30Days,
                    color: AppTheme.waterBlue,
                    trend: state.pricePrediction!.trend,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // AI Recommendation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.harvestGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.harvestGold.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: AppTheme.harvestGold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AI Recommendation',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.pricePrediction!.recommendationLocal,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Nearby Mandi Prices
            if (state.pricePrediction!.nearbyMandiPrices != null) ...[
              Text(
                'Nearby Mandi Prices',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...state.pricePrediction!.nearbyMandiPrices!.entries.map(
                (entry) => _buildMandiPriceRow(entry.key, entry.value),
              ),
            ],
          ] else
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('Select a crop to see price predictions'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryGreen),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.primaryGreen,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard({
    required String label,
    required double price,
    required Color color,
    String? trend,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '₹${price.toStringAsFixed(0)}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (trend != null)
                Icon(
                  trend == 'up' ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 14,
                  color:
                      trend == 'up' ? AppTheme.successGreen : AppTheme.errorRed,
                ),
            ],
          ),
          Text(
            '/quintal',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textHint,
                  fontSize: 10,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildMandiPriceRow(String mandiName, double price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 18,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(mandiName)),
          Text(
            '₹${price.toStringAsFixed(0)}/q',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    String title,
    String titleLocal, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          Text(
            titleLocal,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Filter Listings',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            // Add filter options here
            const Expanded(
              child: Center(child: Text('Filter options coming soon')),
            ),
          ],
        ),
      ),
    );
  }

  void _showBidDialog(String listingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Place Bid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Your Price (₹/quintal)',
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Quantity Needed (quintal)',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Place bid
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bid placed successfully!')),
              );
            },
            child: const Text('Place Bid'),
          ),
        ],
      ),
    );
  }
}
