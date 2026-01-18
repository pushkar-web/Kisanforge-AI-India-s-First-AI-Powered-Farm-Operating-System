/// KisanForge AI - Mandi Price Tracker
/// Real-time and cached mandi prices for major agricultural commodities

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MandiPriceTracker {
  static final MandiPriceTracker _instance = MandiPriceTracker._internal();
  factory MandiPriceTracker() => _instance;
  MandiPriceTracker._internal();

  DateTime? _lastFetch;
  List<MandiPrice> _cachedPrices = [];

  /// Get today's prices (cached or fresh)
  List<MandiPrice> getTodaysPrices() {
    // Return cached if less than 1 hour old
    if (_cachedPrices.isNotEmpty &&
        _lastFetch != null &&
        DateTime.now().difference(_lastFetch!).inHours < 1) {
      return _cachedPrices;
    }

    // Return offline data
    return _offlinePrices;
  }

  /// Fetch live prices from API
  Future<List<MandiPrice>> fetchLivePrices({
    String? state,
    String? commodity,
    String? mandi,
  }) async {
    try {
      // Try government API (data.gov.in)
      final url = Uri.parse(
          'https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070'
          '?api-key=579b464db66ec23bdd000001cdd3946e44ce4aad7209ff7b23ac571b'
          '&format=json&limit=100'
          '${state != null ? "&filters[state]=$state" : ""}'
          '${commodity != null ? "&filters[commodity]=$commodity" : ""}');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['records'] as List? ?? [];

        _cachedPrices = records
            .map((r) => MandiPrice(
                  cropName: r['commodity'] ?? '',
                  variety: r['variety'] ?? '',
                  mandi: r['market'] ?? '',
                  district: r['district'] ?? '',
                  state: r['state'] ?? '',
                  minPrice:
                      double.tryParse(r['min_price']?.toString() ?? '0') ?? 0,
                  maxPrice:
                      double.tryParse(r['max_price']?.toString() ?? '0') ?? 0,
                  price:
                      double.tryParse(r['modal_price']?.toString() ?? '0') ?? 0,
                  date: DateTime.tryParse(r['arrival_date'] ?? '') ??
                      DateTime.now(),
                ))
            .toList();

        _lastFetch = DateTime.now();
        return _cachedPrices;
      }
    } catch (e) {
      debugPrint('MandiPrice: API error - $e');
    }

    return _offlinePrices;
  }

  /// Search prices by crop or mandi
  List<MandiPrice> searchPrices(String query) {
    final lower = query.toLowerCase();
    final prices = _cachedPrices.isNotEmpty ? _cachedPrices : _offlinePrices;

    return prices.where((p) {
      return p.cropName.toLowerCase().contains(lower) ||
          p.mandi.toLowerCase().contains(lower) ||
          p.state.toLowerCase().contains(lower) ||
          p.variety.toLowerCase().contains(lower);
    }).toList();
  }

  /// Get prices for specific crop
  List<MandiPrice> getPricesForCrop(String cropName) {
    final lower = cropName.toLowerCase();
    final prices = _cachedPrices.isNotEmpty ? _cachedPrices : _offlinePrices;

    return prices
        .where((p) => p.cropName.toLowerCase().contains(lower))
        .toList();
  }

  /// Get MSP for crop
  double? getMSP(String cropName) {
    return _mspPrices[cropName.toLowerCase()];
  }

  /// Format prices for AI response
  String formatPricesResponse(List<MandiPrice> prices) {
    if (prices.isEmpty) {
      return '''
💰 **Market Prices**

Unable to fetch current prices. Here's general guidance:

**Checking Current Prices:**
• Visit nearest mandi for today's rates
• Call Kisan Call Center: 1800-180-1551
• Use eNAM app for e-mandi prices

**Tips for Best Price:**
• Check prices in 3-4 mandis before selling
• Grade and clean produce for better rates
• Avoid selling immediately after harvest (glut)
• Consider storage if prices are low

_Connect to internet for live mandi prices!_
''';
    }

    final buffer = StringBuffer();
    buffer.writeln('💰 **Today\'s Mandi Prices**\n');

    // Group by crop
    final byCrop = <String, List<MandiPrice>>{};
    for (final price in prices.take(15)) {
      byCrop.putIfAbsent(price.cropName, () => []).add(price);
    }

    for (final entry in byCrop.entries) {
      buffer.writeln('**${entry.key}:**');
      for (final price in entry.value.take(3)) {
        buffer.writeln('• ${price.mandi}: ₹${price.price.toInt()}/quintal');
        if (price.minPrice > 0 && price.maxPrice > 0) {
          buffer.writeln(
              '  (Min: ₹${price.minPrice.toInt()} - Max: ₹${price.maxPrice.toInt()})');
        }
      }
      buffer.writeln();
    }

    // Add MSP info
    if (prices.isNotEmpty) {
      final msp = getMSP(prices.first.cropName);
      if (msp != null) {
        buffer.writeln('📊 **MSP:** ₹${msp.toInt()}/quintal');
      }
    }

    buffer.writeln('\n_Prices as of ${_formatDate(DateTime.now())}_');
    buffer.writeln('_Visit mandi for exact current rates_');

    return buffer.toString();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // ============ OFFLINE DATA ============

  // MSP 2024-25 (Rabi crops)
  static const Map<String, double> _mspPrices = {
    'wheat': 2275,
    'barley': 1850,
    'gram': 5440,
    'masur': 6425,
    'mustard': 5650,
    'safflower': 5800,
    'paddy': 2203,
    'rice': 2203,
    'jowar': 3180,
    'bajra': 2500,
    'ragi': 3846,
    'maize': 2090,
    'tur': 7000,
    'moong': 8558,
    'urad': 6950,
    'groundnut': 6377,
    'sunflower': 6760,
    'soyabean': 4892,
    'soybean': 4892,
    'sesamum': 8635,
    'nigerseed': 7734,
    'cotton': 6620,
    'jute': 5050,
    'copra': 11160,
    'sugarcane': 315,
  };

  // Sample offline prices (representative)
  static final List<MandiPrice> _offlinePrices = [
    // Wheat
    MandiPrice(
      cropName: 'Wheat',
      variety: 'Lokwan',
      mandi: 'Indore',
      district: 'Indore',
      state: 'Madhya Pradesh',
      minPrice: 2200,
      maxPrice: 2350,
      price: 2280,
      date: DateTime.now(),
    ),
    MandiPrice(
      cropName: 'Wheat',
      variety: 'Sharbati',
      mandi: 'Ujjain',
      district: 'Ujjain',
      state: 'Madhya Pradesh',
      minPrice: 2400,
      maxPrice: 2800,
      price: 2600,
      date: DateTime.now(),
    ),
    MandiPrice(
      cropName: 'Wheat',
      variety: 'Mill Quality',
      mandi: 'Latur',
      district: 'Latur',
      state: 'Maharashtra',
      minPrice: 2100,
      maxPrice: 2300,
      price: 2200,
      date: DateTime.now(),
    ),

    // Rice
    MandiPrice(
      cropName: 'Rice',
      variety: 'Basmati',
      mandi: 'Karnal',
      district: 'Karnal',
      state: 'Haryana',
      minPrice: 3800,
      maxPrice: 4500,
      price: 4200,
      date: DateTime.now(),
    ),
    MandiPrice(
      cropName: 'Rice',
      variety: 'Common',
      mandi: 'Gondia',
      district: 'Gondia',
      state: 'Maharashtra',
      minPrice: 2100,
      maxPrice: 2400,
      price: 2250,
      date: DateTime.now(),
    ),

    // Soybean
    MandiPrice(
      cropName: 'Soybean',
      variety: 'Yellow',
      mandi: 'Indore',
      district: 'Indore',
      state: 'Madhya Pradesh',
      minPrice: 4500,
      maxPrice: 5100,
      price: 4800,
      date: DateTime.now(),
    ),
    MandiPrice(
      cropName: 'Soybean',
      variety: 'Yellow',
      mandi: 'Latur',
      district: 'Latur',
      state: 'Maharashtra',
      minPrice: 4400,
      maxPrice: 4900,
      price: 4650,
      date: DateTime.now(),
    ),

    // Cotton
    MandiPrice(
      cropName: 'Cotton',
      variety: 'Long Staple',
      mandi: 'Rajkot',
      district: 'Rajkot',
      state: 'Gujarat',
      minPrice: 6400,
      maxPrice: 7200,
      price: 6800,
      date: DateTime.now(),
    ),
    MandiPrice(
      cropName: 'Cotton',
      variety: 'Medium Staple',
      mandi: 'Nagpur',
      district: 'Nagpur',
      state: 'Maharashtra',
      minPrice: 6000,
      maxPrice: 6800,
      price: 6400,
      date: DateTime.now(),
    ),

    // Onion
    MandiPrice(
      cropName: 'Onion',
      variety: 'Red',
      mandi: 'Lasalgaon',
      district: 'Nashik',
      state: 'Maharashtra',
      minPrice: 800,
      maxPrice: 1500,
      price: 1200,
      date: DateTime.now(),
    ),
    MandiPrice(
      cropName: 'Onion',
      variety: 'Red',
      mandi: 'Pimpalgaon',
      district: 'Nashik',
      state: 'Maharashtra',
      minPrice: 900,
      maxPrice: 1600,
      price: 1250,
      date: DateTime.now(),
    ),

    // Tomato
    MandiPrice(
      cropName: 'Tomato',
      variety: 'Local',
      mandi: 'Vashi',
      district: 'Mumbai',
      state: 'Maharashtra',
      minPrice: 1500,
      maxPrice: 2500,
      price: 2000,
      date: DateTime.now(),
    ),

    // Potato
    MandiPrice(
      cropName: 'Potato',
      variety: 'Jyoti',
      mandi: 'Agra',
      district: 'Agra',
      state: 'Uttar Pradesh',
      minPrice: 800,
      maxPrice: 1200,
      price: 1000,
      date: DateTime.now(),
    ),

    // Gram/Chana
    MandiPrice(
      cropName: 'Gram',
      variety: 'Desi',
      mandi: 'Indore',
      district: 'Indore',
      state: 'Madhya Pradesh',
      minPrice: 5200,
      maxPrice: 5800,
      price: 5500,
      date: DateTime.now(),
    ),

    // Tur Dal
    MandiPrice(
      cropName: 'Tur',
      variety: 'FAQ',
      mandi: 'Latur',
      district: 'Latur',
      state: 'Maharashtra',
      minPrice: 9000,
      maxPrice: 11000,
      price: 10000,
      date: DateTime.now(),
    ),

    // Groundnut
    MandiPrice(
      cropName: 'Groundnut',
      variety: 'Bold',
      mandi: 'Rajkot',
      district: 'Rajkot',
      state: 'Gujarat',
      minPrice: 5800,
      maxPrice: 6500,
      price: 6200,
      date: DateTime.now(),
    ),

    // Sugarcane
    MandiPrice(
      cropName: 'Sugarcane',
      variety: 'General',
      mandi: 'Pune',
      district: 'Pune',
      state: 'Maharashtra',
      minPrice: 310,
      maxPrice: 350,
      price: 330,
      date: DateTime.now(),
    ),

    // Maize
    MandiPrice(
      cropName: 'Maize',
      variety: 'Yellow',
      mandi: 'Davangere',
      district: 'Davangere',
      state: 'Karnataka',
      minPrice: 2000,
      maxPrice: 2300,
      price: 2150,
      date: DateTime.now(),
    ),
  ];
}

/// Mandi price model
class MandiPrice {
  final String cropName;
  final String variety;
  final String mandi;
  final String district;
  final String state;
  final double minPrice;
  final double maxPrice;
  final double price; // Modal price
  final DateTime date;

  MandiPrice({
    required this.cropName,
    required this.variety,
    required this.mandi,
    required this.district,
    required this.state,
    required this.minPrice,
    required this.maxPrice,
    required this.price,
    required this.date,
  });

  @override
  String toString() {
    return '$cropName at $mandi: ₹${price.toInt()}/quintal';
  }
}
