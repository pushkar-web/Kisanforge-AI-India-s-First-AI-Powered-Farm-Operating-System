/// KisanForge AI - Market Widgets
/// Reusable widgets for market screen

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/market_listing.dart';
import '../../presentation/providers/market_provider.dart';

/// Market Listing Card
class MarketListingCard extends StatelessWidget {
  final MarketListing listing;
  final VoidCallback? onTap;
  final VoidCallback? onBid;
  final VoidCallback? onEdit;
  final bool isOwner;

  const MarketListingCard({
    super.key,
    required this.listing,
    this.onTap,
    this.onBid,
    this.onEdit,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Crop image placeholder
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: listing.images.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              listing.images.first,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.grass,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.grass,
                            color: AppTheme.primaryGreen,
                            size: 28,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              listing.cropName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (listing.isAuction) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.harvestGold,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'AUCTION',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (listing.variety.isNotEmpty)
                          Text(
                            listing.variety,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        Text(
                          '${listing.quantity} ${listing.unit} available',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${listing.pricePerUnit.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      Text(
                        '/${listing.unit}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Description
              if (listing.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  listing.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],

              // Stats row
              const SizedBox(height: 12),
              Row(
                children: [
                  // Seller info
                  if (!isOwner) ...[
                    const Icon(
                      Icons.person_outline,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      listing.farmerName,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],

                  // Location
                  const Icon(
                    Icons.location_on,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      listing.district,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Views
                  const Icon(
                    Icons.visibility,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${listing.viewCount}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  // Auction info or action button
                  if (listing.isAuction && listing.bidCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.harvestGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${listing.bidCount} bids',
                        style: const TextStyle(
                          color: AppTheme.harvestGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Action buttons
              if (!isOwner && onBid != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Contact seller
                        },
                        icon: const Icon(Icons.chat_outlined, size: 18),
                        label: const Text('Contact'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onBid,
                        icon: Icon(
                          listing.isAuction ? Icons.gavel : Icons.shopping_cart,
                          size: 18,
                        ),
                        label: Text(listing.isAuction ? 'Bid' : 'Buy'),
                      ),
                    ),
                  ],
                ),
              ],

              // Owner actions
              if (isOwner && onEdit != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // View responses
                        },
                        icon: const Icon(Icons.inbox, size: 18),
                        label: Text('${listing.inquiryCount} Inquiries'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Crop Filter Chips
class CropFilterChips extends StatelessWidget {
  final String? selectedCrop;
  final Function(String?) onCropSelected;

  const CropFilterChips({
    super.key,
    this.selectedCrop,
    required this.onCropSelected,
  });

  @override
  Widget build(BuildContext context) {
    final crops = [
      'All',
      'Soybean',
      'Cotton',
      'Onion',
      'Wheat',
      'Sugarcane',
      'Rice',
    ];

    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: crops.length,
        itemBuilder: (context, index) {
          final crop = crops[index];
          final isSelected = (selectedCrop == null && crop == 'All') ||
              selectedCrop?.toLowerCase() == crop.toLowerCase();

          return Padding(
            padding: EdgeInsets.only(right: index < crops.length - 1 ? 8 : 0),
            child: FilterChip(
              label: Text(crop),
              selected: isSelected,
              onSelected: (selected) {
                if (crop == 'All') {
                  onCropSelected(null);
                } else {
                  onCropSelected(selected ? crop.toLowerCase() : null);
                }
              },
              selectedColor: AppTheme.primaryGreen.withOpacity(0.2),
              checkmarkColor: AppTheme.primaryGreen,
              labelStyle: TextStyle(
                color:
                    isSelected ? AppTheme.primaryGreen : AppTheme.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Price Chart Widget
class PriceChart extends StatelessWidget {
  final PricePrediction prediction;

  const PriceChart({super.key, required this.prediction});

  @override
  Widget build(BuildContext context) {
    // Simplified price chart - in production, use fl_chart or similar
    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${prediction.cropName} Price Trend',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar('30d ago', prediction.currentMarketPrice * 0.95, 0.7),
                _buildBar('15d ago', prediction.currentMarketPrice * 0.98, 0.8),
                _buildBar('Today', prediction.currentMarketPrice, 0.85),
                _buildBar(
                  '7d',
                  prediction.predictedPrice7Days,
                  0.9,
                  isPrediction: true,
                ),
                _buildBar(
                  '30d',
                  prediction.predictedPrice30Days,
                  1.0,
                  isPrediction: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    String label,
    double price,
    double heightFactor, {
    bool isPrediction = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '₹${price.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: 10,
            color: isPrediction ? AppTheme.waterBlue : AppTheme.textSecondary,
            fontWeight: isPrediction ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 30,
          height: 80 * heightFactor,
          decoration: BoxDecoration(
            color: isPrediction
                ? AppTheme.waterBlue.withOpacity(0.5)
                : AppTheme.primaryGreen,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            border: isPrediction
                ? Border.all(color: AppTheme.waterBlue, width: 2)
                : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isPrediction ? AppTheme.waterBlue : AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
