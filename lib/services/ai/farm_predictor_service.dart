/// KisanForge AI - Farm Predictor Service
/// AI-powered yield and price prediction using Vertex AI

import 'package:logger/logger.dart';

import '../../data/remote/api_client.dart';
import '../../data/models/farm.dart';
import '../../data/models/market_listing.dart';

/// Yield prediction result
class YieldPrediction {
  final String cropName;
  final double predictedYieldQuintalPerAcre;
  final double confidenceScore;
  final double minYield;
  final double maxYield;
  final List<String> factors;
  final List<String> recommendations;
  final Map<String, dynamic>? historicalComparison;
  final DateTime predictionDate;

  YieldPrediction({
    required this.cropName,
    required this.predictedYieldQuintalPerAcre,
    required this.confidenceScore,
    required this.minYield,
    required this.maxYield,
    required this.factors,
    required this.recommendations,
    this.historicalComparison,
    required this.predictionDate,
  });

  factory YieldPrediction.fromJson(Map<String, dynamic> json) {
    return YieldPrediction(
      cropName: json['cropName'] as String,
      predictedYieldQuintalPerAcre:
          (json['predictedYieldQuintalPerAcre'] as num).toDouble(),
      confidenceScore: (json['confidenceScore'] as num).toDouble(),
      minYield: (json['minYield'] as num).toDouble(),
      maxYield: (json['maxYield'] as num).toDouble(),
      factors: List<String>.from(json['factors'] as List),
      recommendations: List<String>.from(json['recommendations'] as List),
      historicalComparison:
          json['historicalComparison'] as Map<String, dynamic>?,
      predictionDate: DateTime.parse(json['predictionDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cropName': cropName,
      'predictedYieldQuintalPerAcre': predictedYieldQuintalPerAcre,
      'confidenceScore': confidenceScore,
      'minYield': minYield,
      'maxYield': maxYield,
      'factors': factors,
      'recommendations': recommendations,
      'historicalComparison': historicalComparison,
      'predictionDate': predictionDate.toIso8601String(),
    };
  }
}

/// Price prediction result
class PricePrediction {
  final String cropName;
  final String variety;
  final double currentMarketPrice;
  final double predictedPrice7Days;
  final double predictedPrice15Days;
  final double predictedPrice30Days;
  final double confidenceScore;
  final String trend; // up, down, stable
  final double trendPercentage;
  final List<String> priceFactors;
  final String recommendation;
  final String recommendationLocal;
  final DateTime bestSellingWindow;
  final Map<String, double>? nearbyMandiPrices;
  final DateTime predictionDate;

  PricePrediction({
    required this.cropName,
    required this.variety,
    required this.currentMarketPrice,
    required this.predictedPrice7Days,
    required this.predictedPrice15Days,
    required this.predictedPrice30Days,
    required this.confidenceScore,
    required this.trend,
    required this.trendPercentage,
    required this.priceFactors,
    required this.recommendation,
    required this.recommendationLocal,
    required this.bestSellingWindow,
    this.nearbyMandiPrices,
    required this.predictionDate,
  });

  factory PricePrediction.fromJson(Map<String, dynamic> json) {
    return PricePrediction(
      cropName: json['cropName'] as String,
      variety: json['variety'] as String,
      currentMarketPrice: (json['currentMarketPrice'] as num).toDouble(),
      predictedPrice7Days: (json['predictedPrice7Days'] as num).toDouble(),
      predictedPrice15Days: (json['predictedPrice15Days'] as num).toDouble(),
      predictedPrice30Days: (json['predictedPrice30Days'] as num).toDouble(),
      confidenceScore: (json['confidenceScore'] as num).toDouble(),
      trend: json['trend'] as String,
      trendPercentage: (json['trendPercentage'] as num).toDouble(),
      priceFactors: List<String>.from(json['priceFactors'] as List),
      recommendation: json['recommendation'] as String,
      recommendationLocal: json['recommendationLocal'] as String,
      bestSellingWindow: DateTime.parse(json['bestSellingWindow'] as String),
      nearbyMandiPrices:
          json['nearbyMandiPrices'] != null
              ? Map<String, double>.from(
                (json['nearbyMandiPrices'] as Map).map(
                  (k, v) => MapEntry(k as String, (v as num).toDouble()),
                ),
              )
              : null,
      predictionDate: DateTime.parse(json['predictionDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cropName': cropName,
      'variety': variety,
      'currentMarketPrice': currentMarketPrice,
      'predictedPrice7Days': predictedPrice7Days,
      'predictedPrice15Days': predictedPrice15Days,
      'predictedPrice30Days': predictedPrice30Days,
      'confidenceScore': confidenceScore,
      'trend': trend,
      'trendPercentage': trendPercentage,
      'priceFactors': priceFactors,
      'recommendation': recommendation,
      'recommendationLocal': recommendationLocal,
      'bestSellingWindow': bestSellingWindow.toIso8601String(),
      'nearbyMandiPrices': nearbyMandiPrices,
      'predictionDate': predictionDate.toIso8601String(),
    };
  }

  bool get isPriceIncreasing => trend == 'up';
  bool get shouldSellNow => !isPriceIncreasing && confidenceScore > 0.7;
}

/// Credit score prediction
class CreditScorePrediction {
  final int score;
  final String rating; // A, B, C, D
  final double eligibleLoanAmount;
  final double suggestedInterestRate;
  final Map<String, double> scoreBreakdown;
  final List<String> improvementSuggestions;
  final List<String> improvementSuggestionsLocal;
  final List<String> eligibleSchemes;
  final DateTime calculatedAt;

  CreditScorePrediction({
    required this.score,
    required this.rating,
    required this.eligibleLoanAmount,
    required this.suggestedInterestRate,
    required this.scoreBreakdown,
    required this.improvementSuggestions,
    required this.improvementSuggestionsLocal,
    required this.eligibleSchemes,
    required this.calculatedAt,
  });

  factory CreditScorePrediction.fromJson(Map<String, dynamic> json) {
    return CreditScorePrediction(
      score: json['score'] as int,
      rating: json['rating'] as String,
      eligibleLoanAmount: (json['eligibleLoanAmount'] as num).toDouble(),
      suggestedInterestRate: (json['suggestedInterestRate'] as num).toDouble(),
      scoreBreakdown: Map<String, double>.from(
        (json['scoreBreakdown'] as Map).map(
          (k, v) => MapEntry(k as String, (v as num).toDouble()),
        ),
      ),
      improvementSuggestions: List<String>.from(
        json['improvementSuggestions'] as List,
      ),
      improvementSuggestionsLocal: List<String>.from(
        json['improvementSuggestionsLocal'] as List,
      ),
      eligibleSchemes: List<String>.from(json['eligibleSchemes'] as List),
      calculatedAt: DateTime.parse(json['calculatedAt'] as String),
    );
  }
}

/// Farm Predictor Service using Vertex AI
class FarmPredictorService {
  final ApiClient _apiClient;
  final Logger _logger = Logger();

  FarmPredictorService(this._apiClient);

  /// Predict crop yield for a farm
  Future<YieldPrediction> predictYield({
    required Farm farm,
    required String cropName,
    DateTime? harvestDate,
  }) async {
    try {
      final response = await _apiClient.post(
        '/ai/predict-yield',
        data: {
          'farmId': farm.id,
          'cropName': cropName,
          'areaAcres': farm.areaInAcres,
          'soilType': farm.soilType,
          'irrigationType': farm.irrigationType,
          'district': farm.district,
          'harvestDate': harvestDate?.toIso8601String(),
          'previousCrops': farm.previousCrops,
        },
      );

      if (response.statusCode == 200) {
        return YieldPrediction.fromJson(response.data);
      }

      throw Exception('Failed to predict yield: ${response.statusMessage}');
    } catch (e) {
      _logger.e('Yield prediction failed', error: e);

      // Return offline/mock prediction for MVP
      return _getMockYieldPrediction(cropName, farm);
    }
  }

  /// Predict market price for a crop
  Future<PricePrediction> predictPrice({
    required String cropName,
    required String variety,
    required String district,
    double? quantity,
  }) async {
    try {
      final response = await _apiClient.post(
        '/ai/predict-price',
        data: {
          'cropName': cropName,
          'variety': variety,
          'district': district,
          'quantity': quantity,
        },
      );

      if (response.statusCode == 200) {
        return PricePrediction.fromJson(response.data);
      }

      throw Exception('Failed to predict price: ${response.statusMessage}');
    } catch (e) {
      _logger.e('Price prediction failed', error: e);

      // Return offline/mock prediction for MVP
      return _getMockPricePrediction(cropName, variety, district);
    }
  }

  /// Calculate credit score for a farmer
  Future<CreditScorePrediction> calculateCreditScore({
    required String userId,
    required List<Farm> farms,
    Map<String, dynamic>? financialData,
  }) async {
    try {
      final response = await _apiClient.post(
        '/ai/calculate-credit-score',
        data: {
          'userId': userId,
          'farms': farms.map((f) => f.toJson()).toList(),
          'financialData': financialData,
        },
      );

      if (response.statusCode == 200) {
        return CreditScorePrediction.fromJson(response.data);
      }

      throw Exception(
        'Failed to calculate credit score: ${response.statusMessage}',
      );
    } catch (e) {
      _logger.e('Credit score calculation failed', error: e);

      // Return offline/mock prediction for MVP
      return _getMockCreditScore(farms);
    }
  }

  /// Get smart recommendations for a listing
  Future<Map<String, dynamic>> getListingRecommendations({
    required MarketListing listing,
  }) async {
    try {
      final response = await _apiClient.post(
        '/ai/listing-recommendations',
        data: listing.toJson(),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Failed to get recommendations');
    } catch (e) {
      _logger.e('Listing recommendations failed', error: e);

      return {
        'suggestedPrice': listing.askingPricePerQuintal * 1.05,
        'priceRating': 'competitive',
        'demandLevel': 'high',
        'bestBuyers': ['FPO', 'Wholesale Traders'],
        'improvementTips': [
          'Add more photos for better visibility',
          'Include quality certificate if available',
        ],
      };
    }
  }

  /// Get seasonal crop recommendations
  Future<List<Map<String, dynamic>>> getCropRecommendations({
    required Farm farm,
    required String season, // kharif, rabi, zaid
  }) async {
    try {
      final response = await _apiClient.get(
        '/ai/crop-recommendations',
        queryParameters: {
          'farmId': farm.id,
          'soilType': farm.soilType,
          'irrigationType': farm.irrigationType,
          'district': farm.district,
          'season': season,
        },
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }

      throw Exception('Failed to get crop recommendations');
    } catch (e) {
      _logger.e('Crop recommendations failed', error: e);

      // Return mock recommendations for MVP
      return _getMockCropRecommendations(farm, season);
    }
  }

  // Mock data generators for offline/MVP mode

  YieldPrediction _getMockYieldPrediction(String cropName, Farm farm) {
    final yieldMap = {
      'cotton': 8.5,
      'soybean': 12.0,
      'sugarcane': 450.0,
      'onion': 120.0,
      'wheat': 22.0,
      'rice': 25.0,
    };

    final baseYield = yieldMap[cropName.toLowerCase()] ?? 15.0;
    final variance = baseYield * 0.15;

    return YieldPrediction(
      cropName: cropName,
      predictedYieldQuintalPerAcre: baseYield,
      confidenceScore: 0.78,
      minYield: baseYield - variance,
      maxYield: baseYield + variance,
      factors: [
        'Soil type: ${farm.soilType}',
        'Irrigation: ${farm.irrigationType}',
        'District average performance',
        'Current weather patterns',
      ],
      recommendations: [
        'Apply recommended fertilizer dose',
        'Monitor for pest attacks during flowering',
        'Ensure timely irrigation',
        'Consider intercropping for soil health',
      ],
      historicalComparison: {
        'lastYear': baseYield * 0.95,
        'districtAverage': baseYield * 1.02,
        'stateAverage': baseYield * 0.98,
      },
      predictionDate: DateTime.now(),
    );
  }

  PricePrediction _getMockPricePrediction(
    String cropName,
    String variety,
    String district,
  ) {
    final priceMap = {
      'cotton': 6500.0,
      'soybean': 4200.0,
      'onion': 1800.0,
      'wheat': 2200.0,
      'rice': 2100.0,
      'sugarcane': 3100.0,
    };

    final basePrice = priceMap[cropName.toLowerCase()] ?? 3000.0;

    return PricePrediction(
      cropName: cropName,
      variety: variety,
      currentMarketPrice: basePrice,
      predictedPrice7Days: basePrice * 1.02,
      predictedPrice15Days: basePrice * 1.05,
      predictedPrice30Days: basePrice * 1.08,
      confidenceScore: 0.72,
      trend: 'up',
      trendPercentage: 5.2,
      priceFactors: [
        'Seasonal demand increase',
        'Lower supply from other states',
        'Export demand',
        'Festival season approaching',
      ],
      recommendation: 'Consider holding for 2-3 weeks for better prices',
      recommendationLocal: 'चांगल्या किमतीसाठी 2-3 आठवडे थांबण्याचा विचार करा',
      bestSellingWindow: DateTime.now().add(const Duration(days: 15)),
      nearbyMandiPrices: {
        'Pune APMC': basePrice * 1.02,
        'Nashik APMC': basePrice * 0.98,
        'Mumbai APMC': basePrice * 1.05,
        'Solapur APMC': basePrice * 0.96,
      },
      predictionDate: DateTime.now(),
    );
  }

  CreditScorePrediction _getMockCreditScore(List<Farm> farms) {
    final totalAcres = farms.fold<double>(0, (sum, f) => sum + f.areaInAcres);

    return CreditScorePrediction(
      score: 720,
      rating: 'B',
      eligibleLoanAmount: totalAcres * 50000, // ₹50k per acre
      suggestedInterestRate: 9.5,
      scoreBreakdown: {
        'landOwnership': 85.0,
        'repaymentHistory': 70.0,
        'cropDiversity': 75.0,
        'irrigation': 80.0,
        'marketAccess': 65.0,
        'insurance': 60.0,
      },
      improvementSuggestions: [
        'Get crop insurance for better score',
        'Register with FPO for market access',
        'Complete KYC verification',
        'Add bank statement for last 6 months',
      ],
      improvementSuggestionsLocal: [
        'चांगल्या स्कोअरसाठी पीक विमा घ्या',
        'बाजारपेठेपर्यंत पोहोचण्यासाठी FPO मध्ये नोंदणी करा',
        'KYC पडताळणी पूर्ण करा',
        'गेल्या 6 महिन्यांचे बँक स्टेटमेंट जोडा',
      ],
      eligibleSchemes: [
        'PM-KISAN',
        'Kisan Credit Card (KCC)',
        'PMFBY Crop Insurance',
        'Soil Health Card Scheme',
      ],
      calculatedAt: DateTime.now(),
    );
  }

  List<Map<String, dynamic>> _getMockCropRecommendations(
    Farm farm,
    String season,
  ) {
    final recommendations = <Map<String, dynamic>>[];

    if (season == 'kharif') {
      recommendations.addAll([
        {
          'cropName': 'Soybean',
          'cropNameLocal': 'सोयाबीन',
          'suitabilityScore': 0.92,
          'expectedYield': 12.0,
          'expectedPrice': 4500.0,
          'waterRequirement': 'medium',
          'duration': 110,
          'reason': 'Excellent for black cotton soil with drip irrigation',
        },
        {
          'cropName': 'Cotton',
          'cropNameLocal': 'कापूस',
          'suitabilityScore': 0.88,
          'expectedYield': 8.5,
          'expectedPrice': 6800.0,
          'waterRequirement': 'medium',
          'duration': 180,
          'reason': 'High market demand and good price trends',
        },
      ]);
    } else if (season == 'rabi') {
      recommendations.addAll([
        {
          'cropName': 'Wheat',
          'cropNameLocal': 'गहू',
          'suitabilityScore': 0.85,
          'expectedYield': 22.0,
          'expectedPrice': 2400.0,
          'waterRequirement': 'medium',
          'duration': 120,
          'reason': 'Stable prices and government MSP support',
        },
        {
          'cropName': 'Gram',
          'cropNameLocal': 'हरभरा',
          'suitabilityScore': 0.82,
          'expectedYield': 10.0,
          'expectedPrice': 5500.0,
          'waterRequirement': 'low',
          'duration': 100,
          'reason': 'Low water requirement, good for residual moisture',
        },
      ]);
    }

    return recommendations;
  }
}
