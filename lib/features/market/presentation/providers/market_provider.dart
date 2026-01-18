/// KisanForge AI - Market Provider
/// State management for marketplace

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/market_listing.dart';
import '../../../../data/models/geo_location.dart';

// Price prediction model
class PricePrediction {
  final String cropId;
  final String cropName;
  final double currentMarketPrice;
  final double predictedPrice7Days;
  final double predictedPrice30Days;
  final String trend; // 'up', 'down', 'stable'
  final double confidence;
  final String recommendation;
  final String recommendationLocal;
  final Map<String, double>? nearbyMandiPrices;

  PricePrediction({
    required this.cropId,
    required this.cropName,
    required this.currentMarketPrice,
    required this.predictedPrice7Days,
    required this.predictedPrice30Days,
    required this.trend,
    required this.confidence,
    required this.recommendation,
    required this.recommendationLocal,
    this.nearbyMandiPrices,
  });
}

// Market state
class MarketState {
  final bool isLoading;
  final String? error;
  final List<MarketListing> activeListings;
  final List<MarketListing> myListings;
  final List<MarketListing> filteredListings;
  final String? selectedCrop;
  final int nearbyCount;
  final PricePrediction? pricePrediction;
  final String searchQuery;

  const MarketState({
    this.isLoading = false,
    this.error,
    this.activeListings = const [],
    this.myListings = const [],
    this.filteredListings = const [],
    this.selectedCrop,
    this.nearbyCount = 0,
    this.pricePrediction,
    this.searchQuery = '',
  });

  MarketState copyWith({
    bool? isLoading,
    String? error,
    List<MarketListing>? activeListings,
    List<MarketListing>? myListings,
    List<MarketListing>? filteredListings,
    String? selectedCrop,
    int? nearbyCount,
    PricePrediction? pricePrediction,
    String? searchQuery,
  }) {
    return MarketState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      activeListings: activeListings ?? this.activeListings,
      myListings: myListings ?? this.myListings,
      filteredListings: filteredListings ?? this.filteredListings,
      selectedCrop: selectedCrop ?? this.selectedCrop,
      nearbyCount: nearbyCount ?? this.nearbyCount,
      pricePrediction: pricePrediction ?? this.pricePrediction,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class MarketNotifier extends StateNotifier<MarketState> {
  MarketNotifier() : super(const MarketState());

  Future<void> loadMarketData() async {
    state = state.copyWith(isLoading: true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock data
      final listings = _getMockListings();
      final myListings =
          listings.where((l) => l.sellerId == 'current_user').toList();

      state = state.copyWith(
        isLoading: false,
        activeListings: listings,
        myListings: myListings,
        filteredListings: listings,
        nearbyCount: listings
            .where(
              (l) => l.distanceFromUser != null && l.distanceFromUser! < 50,
            )
            .length,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void searchListings(String query) {
    state = state.copyWith(searchQuery: query);

    if (query.isEmpty) {
      state = state.copyWith(filteredListings: state.activeListings);
    } else {
      final filtered = state.activeListings.where((listing) {
        return listing.cropName.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
            listing.variety.toLowerCase().contains(query.toLowerCase()) ||
            listing.description.toLowerCase().contains(query.toLowerCase());
      }).toList();

      state = state.copyWith(filteredListings: filtered);
    }
  }

  void filterByCrop(String? crop) {
    state = state.copyWith(selectedCrop: crop);

    if (crop == null || crop.isEmpty) {
      state = state.copyWith(filteredListings: state.activeListings);
    } else {
      final filtered = state.activeListings.where((listing) {
        return listing.cropName.toLowerCase() == crop.toLowerCase();
      }).toList();

      state = state.copyWith(filteredListings: filtered);
    }
  }

  Future<void> loadPricePrediction(String? cropId) async {
    if (cropId == null) return;

    state = state.copyWith(selectedCrop: cropId, isLoading: true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 800));

      // Mock prediction data
      final prediction = _getMockPricePrediction(cropId);
      state = state.copyWith(isLoading: false, pricePrediction: prediction);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createListing(MarketListing listing) async {
    state = state.copyWith(isLoading: true);

    try {
      await Future.delayed(const Duration(seconds: 1));

      final updatedListings = [...state.activeListings, listing];
      final updatedMyListings = [...state.myListings, listing];

      state = state.copyWith(
        isLoading: false,
        activeListings: updatedListings,
        myListings: updatedMyListings,
        filteredListings: updatedListings,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> placeBid(String listingId, double price, double quantity) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      // Update listing with new bid
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  List<MarketListing> _getMockListings() {
    return [
      MarketListing(
        id: '1',
        farmerId: 'farmer_1',
        farmerName: 'Ramesh Patil',
        farmId: 'farm_1',
        cropName: 'Soybean',
        cropNameLocal: 'सोयाबीन',
        variety: 'JS-335',
        quantityInQuintal: 50.0,
        qualityGrade: 'A',
        askingPricePerQuintal: 4500.0,
        description:
            'High quality soybean from this season. Moisture content less than 12%.',
        descriptionLocal:
            'या हंगामातील उच्च दर्जाचे सोयाबीन. ओलावा १२% पेक्षा कमी.',
        imageUrls: ['https://example.com/soybean.jpg'],
        location: GeoLocation(latitude: 19.8762, longitude: 75.3433),
        village: 'Kalamb',
        district: 'Latur',
        status: 'active',
        harvestDate: DateTime.now().subtract(const Duration(days: 10)),
        availableFrom: DateTime.now(),
        availableTill: DateTime.now().add(const Duration(days: 7)),
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now(),
        isAuction: false,
        viewCount: 45,
        inquiryCount: 3,
      ),
      MarketListing(
        id: '2',
        farmerId: 'farmer_2',
        farmerName: 'Santosh More',
        farmId: 'farm_2',
        cropName: 'Cotton',
        cropNameLocal: 'कापूस',
        variety: 'BT Cotton',
        quantityInQuintal: 100.0,
        qualityGrade: 'A',
        askingPricePerQuintal: 6800.0,
        description: 'Premium quality cotton, hand-picked and well dried.',
        descriptionLocal:
            'उच्च दर्जाचा कापूस, हाताने वेचलेला आणि चांगला वाळलेला.',
        imageUrls: [],
        location: GeoLocation(latitude: 19.9012, longitude: 75.3521),
        village: 'Udgir',
        district: 'Latur',
        status: 'active',
        harvestDate: DateTime.now().subtract(const Duration(days: 7)),
        availableFrom: DateTime.now(),
        availableTill: DateTime.now().add(const Duration(days: 5)),
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        updatedAt: DateTime.now(),
        isAuction: true,
        currentBidPrice: 6500.0,
        bidCount: 4,
        viewCount: 89,
        inquiryCount: 7,
      ),
      MarketListing(
        id: '3',
        farmerId: 'current_user',
        farmerName: 'You',
        farmId: 'farm_3',
        cropName: 'Onion',
        cropNameLocal: 'कांदा',
        variety: 'Nashik Red',
        quantityInQuintal: 25.0,
        qualityGrade: 'B',
        askingPricePerQuintal: 2200.0,
        description: 'Fresh onions from my farm. Good size and color.',
        descriptionLocal: 'माझ्या शेतातील ताजे कांदे. चांगला आकार आणि रंग.',
        imageUrls: [],
        location: GeoLocation(latitude: 19.8800, longitude: 75.3400),
        village: 'Ausa',
        district: 'Latur',
        status: 'active',
        harvestDate: DateTime.now().subtract(const Duration(days: 3)),
        availableFrom: DateTime.now(),
        availableTill: DateTime.now().add(const Duration(days: 6)),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
        isAuction: false,
        viewCount: 23,
        inquiryCount: 2,
      ),
    ];
  }

  PricePrediction _getMockPricePrediction(String cropId) {
    final predictions = {
      'soybean': PricePrediction(
        cropId: 'soybean',
        cropName: 'Soybean',
        currentMarketPrice: 4500,
        predictedPrice7Days: 4650,
        predictedPrice30Days: 4800,
        trend: 'up',
        confidence: 0.78,
        recommendation:
            'Hold for 2-3 weeks. Prices expected to rise due to export demand.',
        recommendationLocal:
            '२-३ आठवडे थांबा. निर्यातीच्या मागणीमुळे भाव वाढण्याची शक्यता.',
        nearbyMandiPrices: {
          'Latur APMC': 4520.0,
          'Solapur APMC': 4480.0,
          'Pune APMC': 4600.0,
          'Nashik APMC': 4450.0,
        },
      ),
      'cotton': PricePrediction(
        cropId: 'cotton',
        cropName: 'Cotton',
        currentMarketPrice: 6800,
        predictedPrice7Days: 6750,
        predictedPrice30Days: 6600,
        trend: 'down',
        confidence: 0.65,
        recommendation:
            'Consider selling now. Prices may decline as new arrivals increase.',
        recommendationLocal:
            'आत्ता विक्री करण्याचा विचार करा. नवीन आवक वाढल्याने भाव कमी होऊ शकतात.',
        nearbyMandiPrices: {
          'Jalgaon APMC': 6850.0,
          'Nagpur APMC': 6780.0,
          'Akola APMC': 6700.0,
        },
      ),
      'onion': PricePrediction(
        cropId: 'onion',
        cropName: 'Onion',
        currentMarketPrice: 2200,
        predictedPrice7Days: 2400,
        predictedPrice30Days: 2800,
        trend: 'up',
        confidence: 0.82,
        recommendation:
            'Strong hold. Festival season and export demand will push prices up.',
        recommendationLocal:
            'विक्री थांबवा. सणासुदीचा हंगाम आणि निर्यातीमुळे भाव वाढतील.',
        nearbyMandiPrices: {
          'Nashik APMC': 2250.0,
          'Lasalgaon APMC': 2180.0,
          'Pimpalgaon APMC': 2220.0,
        },
      ),
    };

    return predictions[cropId.toLowerCase()] ?? predictions['soybean']!;
  }
}

final marketProvider = StateNotifierProvider<MarketNotifier, MarketState>(
  (ref) => MarketNotifier(),
);
