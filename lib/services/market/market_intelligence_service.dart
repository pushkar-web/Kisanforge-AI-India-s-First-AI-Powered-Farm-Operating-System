/// KisanForge AI - Market Intelligence Service
/// AI-powered market price predictions and insights

import 'dart:math' as math;

class MarketIntelligenceService {
  static final MarketIntelligenceService _instance =
      MarketIntelligenceService._internal();
  factory MarketIntelligenceService() => _instance;
  MarketIntelligenceService._internal();

  // Simulated historical price data (in production, this would come from APIs)
  final Map<String, List<PriceDataPoint>> _historicalPrices = {};

  /// Get current market prices for a commodity
  Future<MarketPrice?> getCurrentPrice(String commodity, String market) async {
    // In production, this would call actual APMC/eNAM APIs
    final prices = _getSimulatedPrices(commodity);
    if (prices.isNotEmpty) {
      return prices.first;
    }
    return null;
  }

  /// Get price trend analysis
  PriceTrendAnalysis analyzePriceTrend(String commodity, int days) {
    final historicalData = _generateHistoricalData(commodity, days);

    if (historicalData.length < 2) {
      return PriceTrendAnalysis(
        trend: PriceTrend.stable,
        percentChange: 0,
        volatility: 0,
        recommendation: 'Insufficient data for analysis',
        recommendationLocal: 'विश्लेषणासाठी अपुरा डेटा',
      );
    }

    // Calculate trend
    final firstPrice = historicalData.first.price;
    final lastPrice = historicalData.last.price;
    final percentChange = ((lastPrice - firstPrice) / firstPrice) * 100;

    // Calculate volatility (standard deviation)
    final prices = historicalData.map((d) => d.price).toList();
    final mean = prices.reduce((a, b) => a + b) / prices.length;
    final variance =
        prices.map((p) => math.pow(p - mean, 2)).reduce((a, b) => a + b) /
            prices.length;
    final volatility = math.sqrt(variance);

    // Determine trend
    PriceTrend trend;
    if (percentChange > 5) {
      trend = PriceTrend.stronglyBullish;
    } else if (percentChange > 2) {
      trend = PriceTrend.bullish;
    } else if (percentChange < -5) {
      trend = PriceTrend.stronglyBearish;
    } else if (percentChange < -2) {
      trend = PriceTrend.bearish;
    } else {
      trend = PriceTrend.stable;
    }

    // Generate recommendation
    String recommendation;
    String recommendationLocal;

    if (trend == PriceTrend.stronglyBullish || trend == PriceTrend.bullish) {
      recommendation =
          'Prices are rising. Consider holding for better rates or sell now at good prices.';
      recommendationLocal =
          'भाव वाढत आहेत. चांगल्या दराने विकण्याचा विचार करा किंवा आणखी वाढ होण्याची प्रतीक्षा करा.';
    } else if (trend == PriceTrend.stronglyBearish ||
        trend == PriceTrend.bearish) {
      recommendation =
          'Prices are falling. Sell soon or wait for market recovery.';
      recommendationLocal =
          'भाव घसरत आहेत. लवकर विकरी करा किंवा बाजार सुधारण्याची प्रतीक्षा करा.';
    } else {
      recommendation = 'Prices are stable. Good time for planned selling.';
      recommendationLocal = 'भाव स्थिर आहेत. नियोजित विक्रीसाठी चांगली वेळ.';
    }

    return PriceTrendAnalysis(
      trend: trend,
      percentChange: percentChange,
      volatility: volatility,
      recommendation: recommendation,
      recommendationLocal: recommendationLocal,
      historicalData: historicalData,
    );
  }

  /// Predict future prices using simple moving average
  List<PricePrediction> predictPrices(String commodity, int daysAhead) {
    final historicalData = _generateHistoricalData(commodity, 30);
    final predictions = <PricePrediction>[];

    if (historicalData.isEmpty) return predictions;

    // Calculate 7-day moving average
    final recentPrices = historicalData.take(7).map((d) => d.price).toList();
    final movingAverage =
        recentPrices.reduce((a, b) => a + b) / recentPrices.length;

    // Calculate trend coefficient
    final trendCoefficient =
        (historicalData.last.price - historicalData.first.price) /
            historicalData.length;

    for (int i = 1; i <= daysAhead; i++) {
      final date = DateTime.now().add(Duration(days: i));

      // Simple prediction with trend and some randomness
      final basePrice = movingAverage + (trendCoefficient * i);
      final randomFactor =
          1 + (math.Random().nextDouble() - 0.5) * 0.02; // ±1% random
      final predictedPrice = basePrice * randomFactor;

      // Confidence decreases over time
      final confidence = math.max(0.5, 0.95 - (i * 0.03));

      predictions.add(PricePrediction(
        date: date,
        predictedPrice: predictedPrice,
        lowerBound: predictedPrice * 0.95,
        upperBound: predictedPrice * 1.05,
        confidence: confidence,
      ));
    }

    return predictions;
  }

  /// Get best selling time recommendation
  BestTimeToSell getBestSellingTime(String commodity) {
    final analysis = analyzePriceTrend(commodity, 30);
    final predictions = predictPrices(commodity, 14);

    if (predictions.isEmpty) {
      return BestTimeToSell(
        recommendation: SellRecommendation.wait,
        bestDate: DateTime.now().add(const Duration(days: 7)),
        expectedPrice: 0,
        reasoning: 'Not enough data for prediction',
        reasoningLocal: 'अंदाजासाठी पुरेसा डेटा नाही',
      );
    }

    // Find best predicted price
    var bestPrediction = predictions.first;
    for (var prediction in predictions) {
      if (prediction.predictedPrice > bestPrediction.predictedPrice) {
        bestPrediction = prediction;
      }
    }

    // Current price (latest)
    final currentPrice = _getSimulatedPrices(commodity).first.modalPrice;

    // Determine recommendation
    SellRecommendation recommendation;
    String reasoning;
    String reasoningLocal;

    if (bestPrediction.predictedPrice > currentPrice * 1.05) {
      recommendation = SellRecommendation.wait;
      reasoning =
          'Prices expected to rise ${((bestPrediction.predictedPrice - currentPrice) / currentPrice * 100).toStringAsFixed(1)}% in ${bestPrediction.date.difference(DateTime.now()).inDays} days.';
      reasoningLocal =
          '${bestPrediction.date.difference(DateTime.now()).inDays} दिवसांत भाव ${((bestPrediction.predictedPrice - currentPrice) / currentPrice * 100).toStringAsFixed(1)}% वाढण्याची शक्यता.';
    } else if (analysis.trend == PriceTrend.bearish ||
        analysis.trend == PriceTrend.stronglyBearish) {
      recommendation = SellRecommendation.sellNow;
      reasoning = 'Prices are falling. Selling now is recommended.';
      reasoningLocal = 'भाव घसरत आहेत. आता विकण्याची शिफारस.';
    } else {
      recommendation = SellRecommendation.goodTime;
      reasoning = 'Prices are stable. Good time to sell at current rates.';
      reasoningLocal = 'भाव स्थिर आहेत. सध्याच्या दराने विकण्याची चांगली वेळ.';
    }

    return BestTimeToSell(
      recommendation: recommendation,
      bestDate: bestPrediction.date,
      expectedPrice: bestPrediction.predictedPrice,
      reasoning: reasoning,
      reasoningLocal: reasoningLocal,
      predictions: predictions,
    );
  }

  /// Get market comparison across different mandis
  List<MarketComparison> compareMarkets(String commodity) {
    final markets = [
      'Pune APMC',
      'Mumbai APMC',
      'Nashik APMC',
      'Kolhapur APMC',
      'Aurangabad APMC'
    ];
    final comparisons = <MarketComparison>[];

    final basePrice = _getBasePrice(commodity);

    for (var market in markets) {
      // Simulate different prices at different markets
      final variation = (math.Random().nextDouble() - 0.5) * 0.2; // ±10%
      final price = basePrice * (1 + variation);
      final distance =
          (math.Random().nextDouble() * 100 + 10).round(); // 10-110 km

      comparisons.add(MarketComparison(
        marketName: market,
        currentPrice: price,
        distanceKm: distance.toDouble(),
        transportCostPerQuintal: distance * 8.0, // ₹8 per km per quintal
        netPriceAfterTransport: price - (distance * 8.0),
        availability:
            math.Random().nextBool() ? Availability.high : Availability.medium,
      ));
    }

    // Sort by net price (highest first)
    comparisons.sort(
        (a, b) => b.netPriceAfterTransport.compareTo(a.netPriceAfterTransport));

    return comparisons;
  }

  /// Get demand forecast
  DemandForecast getDemandForecast(String commodity) {
    // Simulate demand analysis
    final seasonalFactors = _getSeasonalDemandFactor(commodity);

    return DemandForecast(
      commodity: commodity,
      currentDemand: seasonalFactors['current'] ?? DemandLevel.medium,
      expectedDemand: seasonalFactors['expected'] ?? DemandLevel.medium,
      peakDemandMonth: seasonalFactors['peakMonth'] ?? 'Unknown',
      factors: [
        DemandFactor(
          factor: 'Festival Season',
          impact: DemandImpact.positive,
          description: 'Upcoming festivals increase demand',
        ),
        DemandFactor(
          factor: 'Monsoon End',
          impact: DemandImpact.positive,
          description: 'Better transportation and storage',
        ),
      ],
    );
  }

  // Private helper methods
  List<MarketPrice> _getSimulatedPrices(String commodity) {
    final basePrice = _getBasePrice(commodity);

    return [
      MarketPrice(
        commodity: commodity,
        market: 'Pune APMC',
        minPrice: basePrice * 0.9,
        maxPrice: basePrice * 1.1,
        modalPrice: basePrice,
        date: DateTime.now(),
        arrivals: 500,
        unit: 'quintal',
      ),
    ];
  }

  double _getBasePrice(String commodity) {
    final prices = {
      'soybean': 4500.0,
      'cotton': 6500.0,
      'wheat': 2200.0,
      'rice': 2800.0,
      'maize': 1800.0,
      'sugarcane': 3200.0,
      'onion': 1500.0,
      'tomato': 2500.0,
      'potato': 1200.0,
    };
    return prices[commodity.toLowerCase()] ?? 2000.0;
  }

  List<PriceDataPoint> _generateHistoricalData(String commodity, int days) {
    final basePrice = _getBasePrice(commodity);
    final data = <PriceDataPoint>[];

    var currentPrice = basePrice;
    for (int i = days; i >= 0; i--) {
      // Random walk with slight trend
      final change = (math.Random().nextDouble() - 0.48) * basePrice * 0.02;
      currentPrice += change;
      currentPrice =
          math.max(basePrice * 0.7, math.min(basePrice * 1.3, currentPrice));

      data.add(PriceDataPoint(
        date: DateTime.now().subtract(Duration(days: i)),
        price: currentPrice,
        volume: (math.Random().nextDouble() * 1000 + 200).round(),
      ));
    }

    return data;
  }

  Map<String, dynamic> _getSeasonalDemandFactor(String commodity) {
    final month = DateTime.now().month;

    // Simplified seasonal patterns
    if (commodity.toLowerCase() == 'soybean') {
      return {
        'current':
            month >= 10 && month <= 12 ? DemandLevel.high : DemandLevel.medium,
        'expected': DemandLevel.high,
        'peakMonth': 'November',
      };
    } else if (commodity.toLowerCase() == 'wheat') {
      return {
        'current':
            month >= 3 && month <= 5 ? DemandLevel.high : DemandLevel.medium,
        'expected': DemandLevel.medium,
        'peakMonth': 'April',
      };
    }

    return {
      'current': DemandLevel.medium,
      'expected': DemandLevel.medium,
      'peakMonth': 'Year-round',
    };
  }
}

// Data classes
enum PriceTrend {
  stronglyBullish,
  bullish,
  stable,
  bearish,
  stronglyBearish,
}

enum SellRecommendation {
  sellNow,
  goodTime,
  wait,
  notRecommended,
}

enum Availability {
  low,
  medium,
  high,
}

enum DemandLevel {
  low,
  medium,
  high,
  veryHigh,
}

enum DemandImpact {
  positive,
  negative,
  neutral,
}

class MarketPrice {
  final String commodity;
  final String market;
  final double minPrice;
  final double maxPrice;
  final double modalPrice;
  final DateTime date;
  final int arrivals;
  final String unit;

  MarketPrice({
    required this.commodity,
    required this.market,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    required this.date,
    required this.arrivals,
    required this.unit,
  });
}

class PriceDataPoint {
  final DateTime date;
  final double price;
  final int volume;

  PriceDataPoint({
    required this.date,
    required this.price,
    required this.volume,
  });
}

class PriceTrendAnalysis {
  final PriceTrend trend;
  final double percentChange;
  final double volatility;
  final String recommendation;
  final String recommendationLocal;
  final List<PriceDataPoint>? historicalData;

  PriceTrendAnalysis({
    required this.trend,
    required this.percentChange,
    required this.volatility,
    required this.recommendation,
    required this.recommendationLocal,
    this.historicalData,
  });
}

class PricePrediction {
  final DateTime date;
  final double predictedPrice;
  final double lowerBound;
  final double upperBound;
  final double confidence;

  PricePrediction({
    required this.date,
    required this.predictedPrice,
    required this.lowerBound,
    required this.upperBound,
    required this.confidence,
  });
}

class BestTimeToSell {
  final SellRecommendation recommendation;
  final DateTime bestDate;
  final double expectedPrice;
  final String reasoning;
  final String reasoningLocal;
  final List<PricePrediction>? predictions;

  BestTimeToSell({
    required this.recommendation,
    required this.bestDate,
    required this.expectedPrice,
    required this.reasoning,
    required this.reasoningLocal,
    this.predictions,
  });
}

class MarketComparison {
  final String marketName;
  final double currentPrice;
  final double distanceKm;
  final double transportCostPerQuintal;
  final double netPriceAfterTransport;
  final Availability availability;

  MarketComparison({
    required this.marketName,
    required this.currentPrice,
    required this.distanceKm,
    required this.transportCostPerQuintal,
    required this.netPriceAfterTransport,
    required this.availability,
  });
}

class DemandForecast {
  final String commodity;
  final DemandLevel currentDemand;
  final DemandLevel expectedDemand;
  final String peakDemandMonth;
  final List<DemandFactor> factors;

  DemandForecast({
    required this.commodity,
    required this.currentDemand,
    required this.expectedDemand,
    required this.peakDemandMonth,
    required this.factors,
  });
}

class DemandFactor {
  final String factor;
  final DemandImpact impact;
  final String description;

  DemandFactor({
    required this.factor,
    required this.impact,
    required this.description,
  });
}
