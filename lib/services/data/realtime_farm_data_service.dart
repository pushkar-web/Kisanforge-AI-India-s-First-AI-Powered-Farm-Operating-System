/// KisanForge AI - Real-Time Farm Data Service
/// Aggregates all farm data for AI-powered insights

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../weather/weather_service.dart';
import '../market/market_intelligence_service.dart';
import '../../data/models/farm.dart';
import '../../data/models/crop_health.dart';
import '../../data/models/advisor_alert.dart';

/// Real-time farm data aggregator for AI context
class RealtimeFarmDataService {
  static final RealtimeFarmDataService _instance =
      RealtimeFarmDataService._internal();
  factory RealtimeFarmDataService() => _instance;
  RealtimeFarmDataService._internal();

  final WeatherService _weatherService = WeatherService();
  final MarketIntelligenceService _marketService = MarketIntelligenceService();

  // Cached data with timestamps
  FarmDataSnapshot? _cachedSnapshot;
  DateTime? _lastFetchTime;
  static const _cacheDuration = Duration(minutes: 5);

  // Stream controllers for real-time updates
  final _dataStreamController = StreamController<FarmDataSnapshot>.broadcast();
  Stream<FarmDataSnapshot> get dataStream => _dataStreamController.stream;

  Timer? _refreshTimer;

  /// Initialize real-time data fetching
  void startRealTimeUpdates({Duration interval = const Duration(minutes: 10)}) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(interval, (_) => refreshAllData());
    refreshAllData(); // Fetch immediately
  }

  /// Stop real-time updates
  void stopRealTimeUpdates() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  /// Get current farm data snapshot (cached or fresh)
  Future<FarmDataSnapshot> getFarmDataSnapshot(
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedSnapshot != null && _lastFetchTime != null) {
      if (DateTime.now().difference(_lastFetchTime!) < _cacheDuration) {
        return _cachedSnapshot!;
      }
    }
    return await refreshAllData();
  }

  /// Refresh all farm data
  Future<FarmDataSnapshot> refreshAllData() async {
    try {
      // Get user's farms
      final farms = await _getUserFarms();
      final primaryFarm = farms.isNotEmpty ? farms.first : null;

      // Get location
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
      } catch (e) {
        debugPrint('Location error: $e');
      }

      final lat =
          position?.latitude ?? primaryFarm?.location.latitude ?? 19.0760;
      final lon =
          position?.longitude ?? primaryFarm?.location.longitude ?? 72.8777;

      // Fetch weather data
      final currentWeather = await _weatherService.getCurrentWeather(
        latitude: lat,
        longitude: lon,
      );
      final weatherForecast = await _weatherService.getWeatherForecast(
        latitude: lat,
        longitude: lon,
        days: 7,
      );
      final agriAlerts = await _weatherService.getAgriAlerts(
        latitude: lat,
        longitude: lon,
        crops: primaryFarm?.currentCrops,
      );

      // Get market prices for user's crops
      final cropPrices = <String, MarketPriceData>{};
      final crops = _getAllUserCrops(farms);
      for (final crop in crops.take(5)) {
        final price = await _marketService.getCurrentPrice(crop, 'Local Mandi');
        final trend = _marketService.analyzePriceTrend(crop, 7);
        final prediction = _marketService.predictPrices(crop, 3);

        cropPrices[crop] = MarketPriceData(
          currentPrice: price,
          trend: trend,
          predictions: prediction,
          bestTimeToSell: _marketService.getBestSellingTime(crop),
        );
      }

      // Get recent crop health data
      final cropHealthData = await _getRecentCropHealth();

      // Calculate farm health score
      final healthScore = _calculateFarmHealthScore(
        farms: farms,
        weather: currentWeather,
        alerts: agriAlerts,
        cropHealth: cropHealthData,
      );

      // Generate insights
      final insights = _generateInsights(
        weather: currentWeather,
        forecast: weatherForecast,
        alerts: agriAlerts,
        prices: cropPrices,
        farms: farms,
      );

      final snapshot = FarmDataSnapshot(
        timestamp: DateTime.now(),
        farms: farms,
        primaryFarm: primaryFarm,
        currentWeather: currentWeather,
        weatherForecast: weatherForecast,
        agriAlerts: agriAlerts,
        cropPrices: cropPrices,
        cropHealthRecords: cropHealthData,
        farmHealthScore: healthScore,
        insights: insights,
        userLocation: position != null
            ? UserLocation(latitude: lat, longitude: lon)
            : null,
      );

      _cachedSnapshot = snapshot;
      _lastFetchTime = DateTime.now();
      _dataStreamController.add(snapshot);

      return snapshot;
    } catch (e) {
      debugPrint('Error fetching farm data: $e');
      return _cachedSnapshot ?? FarmDataSnapshot.empty();
    }
  }

  /// Get formatted context for AI assistant
  Future<String> getAIContext() async {
    final snapshot = await getFarmDataSnapshot();
    return snapshot.toAIPromptContext();
  }

  /// Get quick summary for chat suggestions
  Future<QuickDataSummary> getQuickSummary() async {
    final snapshot = await getFarmDataSnapshot();
    return QuickDataSummary.fromSnapshot(snapshot);
  }

  Future<List<Farm>> _getUserFarms() async {
    try {
      final box = await Hive.openBox<Farm>('farms');
      return box.values.toList();
    } catch (e) {
      debugPrint('Error loading farms: $e');
      return [];
    }
  }

  List<String> _getAllUserCrops(List<Farm> farms) {
    final crops = <String>{};
    for (final farm in farms) {
      crops.addAll(farm.currentCrops);
      if (farm.primaryCrop != null) {
        crops.add(farm.primaryCrop!);
      }
    }
    return crops.toList();
  }

  Future<List<CropHealth>> _getRecentCropHealth() async {
    try {
      final box = await Hive.openBox<CropHealth>('crop_health');
      final records = box.values.toList();
      records.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
      return records.take(10).toList();
    } catch (e) {
      return [];
    }
  }

  double _calculateFarmHealthScore({
    required List<Farm> farms,
    WeatherData? weather,
    List<AgriWeatherAlert>? alerts,
    List<CropHealth>? cropHealth,
  }) {
    if (farms.isEmpty) return 0.5;

    double score = 1.0;

    // Weather impact
    if (weather != null) {
      if (weather.temperature < 5 || weather.temperature > 42) {
        score -= 0.2;
      }
      if ((weather.rainfall ?? 0) > 50) {
        score -= 0.15;
      }
    }

    // Alert impact
    if (alerts != null) {
      for (final alert in alerts) {
        if (alert.severity == Severity.critical)
          score -= 0.15;
        else if (alert.severity == Severity.high)
          score -= 0.1;
        else
          score -= 0.05;
      }
    }

    // Crop health impact
    if (cropHealth != null && cropHealth.isNotEmpty) {
      final recentHealthy =
          cropHealth.where((c) => c.status == 'healthy').length;
      final healthRatio = recentHealthy / cropHealth.length;
      score = score * (0.7 + (healthRatio * 0.3));
    }

    return score.clamp(0.0, 1.0);
  }

  List<FarmInsight> _generateInsights({
    WeatherData? weather,
    List<WeatherData>? forecast,
    List<AgriWeatherAlert>? alerts,
    Map<String, MarketPriceData>? prices,
    List<Farm>? farms,
  }) {
    final insights = <FarmInsight>[];

    // Weather-based insights
    if (weather != null) {
      if (weather.humidity > 80) {
        insights.add(FarmInsight(
          type: InsightType.warning,
          title: 'High Humidity Alert',
          description:
              'Humidity is ${weather.humidity.toStringAsFixed(0)}%. Watch for fungal diseases.',
          actionable: 'Apply preventive fungicide',
          priority: 1,
        ));
      }

      if (weather.temperature > 35) {
        insights.add(FarmInsight(
          type: InsightType.action,
          title: 'High Temperature',
          description:
              'Temperature is ${weather.temperature.toStringAsFixed(0)}°C. Crops may need extra water.',
          actionable: 'Increase irrigation frequency',
          priority: 1,
        ));
      }
    }

    // Alert-based insights
    if (alerts != null) {
      for (final alert in alerts.take(3)) {
        insights.add(FarmInsight(
          type: InsightType.alert,
          title: alert.title,
          description: alert.message,
          actionable: alert.actions.isNotEmpty ? alert.actions.first : null,
          priority: alert.severity == Severity.critical ? 0 : 1,
        ));
      }
    }

    // Market insights
    if (prices != null) {
      for (final entry in prices.entries) {
        final data = entry.value;
        if (data.trend.trend == PriceTrend.stronglyBullish) {
          insights.add(FarmInsight(
            type: InsightType.opportunity,
            title: '${entry.key} Prices Rising',
            description:
                'Prices up ${data.trend.percentChange.toStringAsFixed(1)}% this week.',
            actionable: 'Consider selling soon',
            priority: 2,
          ));
        } else if (data.trend.trend == PriceTrend.stronglyBearish) {
          insights.add(FarmInsight(
            type: InsightType.warning,
            title: '${entry.key} Prices Falling',
            description:
                'Prices down ${data.trend.percentChange.abs().toStringAsFixed(1)}%.',
            actionable:
                'Wait for price recovery or sell to avoid further losses',
            priority: 2,
          ));
        }
      }
    }

    // Sort by priority
    insights.sort((a, b) => a.priority.compareTo(b.priority));
    return insights;
  }

  void dispose() {
    _refreshTimer?.cancel();
    _dataStreamController.close();
  }
}

/// Complete snapshot of farm data
class FarmDataSnapshot {
  final DateTime timestamp;
  final List<Farm> farms;
  final Farm? primaryFarm;
  final WeatherData? currentWeather;
  final List<WeatherData> weatherForecast;
  final List<AgriWeatherAlert> agriAlerts;
  final Map<String, MarketPriceData> cropPrices;
  final List<CropHealth> cropHealthRecords;
  final double farmHealthScore;
  final List<FarmInsight> insights;
  final UserLocation? userLocation;

  FarmDataSnapshot({
    required this.timestamp,
    required this.farms,
    this.primaryFarm,
    this.currentWeather,
    this.weatherForecast = const [],
    this.agriAlerts = const [],
    this.cropPrices = const {},
    this.cropHealthRecords = const [],
    this.farmHealthScore = 0.5,
    this.insights = const [],
    this.userLocation,
  });

  factory FarmDataSnapshot.empty() {
    return FarmDataSnapshot(
      timestamp: DateTime.now(),
      farms: [],
    );
  }

  /// Convert to AI-readable context string
  String toAIPromptContext() {
    final buffer = StringBuffer();
    buffer.writeln('=== REAL-TIME FARM DATA ===');
    buffer.writeln('Data Updated: ${timestamp.toIso8601String()}');
    buffer.writeln('');

    // Farm info
    if (primaryFarm != null) {
      buffer.writeln('📍 PRIMARY FARM:');
      buffer.writeln('  Name: ${primaryFarm!.name}');
      buffer.writeln('  Area: ${primaryFarm!.areaInAcres} acres');
      buffer.writeln('  Soil Type: ${primaryFarm!.soilType}');
      buffer.writeln('  Irrigation: ${primaryFarm!.irrigationType}');
      buffer.writeln(
          '  Location: ${primaryFarm!.district}, ${primaryFarm!.state}');
      buffer
          .writeln('  Current Crops: ${primaryFarm!.currentCrops.join(", ")}');
      if (primaryFarm!.primaryCrop != null) {
        buffer.writeln('  Primary Crop: ${primaryFarm!.primaryCrop}');
      }
      buffer.writeln('');
    }

    // Weather info
    if (currentWeather != null) {
      buffer.writeln('🌤️ CURRENT WEATHER:');
      buffer.writeln(
          '  Temperature: ${currentWeather!.temperature.toStringAsFixed(1)}°C');
      buffer.writeln(
          '  Humidity: ${currentWeather!.humidity.toStringAsFixed(0)}%');
      buffer.writeln(
          '  Rainfall: ${currentWeather!.rainfall?.toStringAsFixed(1) ?? "0"}mm');
      buffer.writeln(
          '  Wind: ${currentWeather!.windSpeed?.toStringAsFixed(0) ?? "N/A"} km/h');
      buffer.writeln('  Condition: ${currentWeather!.condition}');
      buffer.writeln('');
    }

    // Forecast summary
    if (weatherForecast.isNotEmpty) {
      buffer.writeln('📅 WEATHER FORECAST (Next 3 Days):');
      for (var i = 0; i < weatherForecast.take(3).length; i++) {
        final day = weatherForecast[i];
        buffer.writeln(
            '  Day ${i + 1}: ${day.minTemp?.toStringAsFixed(0)}-${day.maxTemp?.toStringAsFixed(0)}°C, Rain: ${day.rainfall?.toStringAsFixed(0)}mm');
      }
      buffer.writeln('');
    }

    // Alerts
    if (agriAlerts.isNotEmpty) {
      buffer.writeln('⚠️ ACTIVE ALERTS:');
      for (final alert in agriAlerts.take(3)) {
        buffer.writeln(
            '  - [${alert.severity.name.toUpperCase()}] ${alert.title}');
        buffer.writeln('    ${alert.message}');
      }
      buffer.writeln('');
    }

    // Market prices
    if (cropPrices.isNotEmpty) {
      buffer.writeln('💰 MARKET PRICES:');
      for (final entry in cropPrices.entries) {
        final data = entry.value;
        if (data.currentPrice != null) {
          buffer.writeln(
              '  ${entry.key}: ₹${data.currentPrice!.modalPrice.toStringAsFixed(0)}/quintal');
          buffer.writeln(
              '    Trend: ${data.trend.trend.name} (${data.trend.percentChange >= 0 ? '+' : ''}${data.trend.percentChange.toStringAsFixed(1)}%)');
        }
      }
      buffer.writeln('');
    }

    // Health score
    buffer.writeln(
        '📊 FARM HEALTH SCORE: ${(farmHealthScore * 100).toStringAsFixed(0)}%');
    buffer.writeln('');

    // Key insights
    if (insights.isNotEmpty) {
      buffer.writeln('💡 KEY INSIGHTS:');
      for (final insight in insights.take(5)) {
        buffer.writeln('  • ${insight.title}: ${insight.description}');
        if (insight.actionable != null) {
          buffer.writeln('    → Action: ${insight.actionable}');
        }
      }
    }

    buffer.writeln('');
    buffer.writeln('=== END FARM DATA ===');

    return buffer.toString();
  }

  /// Get condensed summary
  String toQuickSummary() {
    final parts = <String>[];

    if (currentWeather != null) {
      parts.add(
          'Weather: ${currentWeather!.temperature.toStringAsFixed(0)}°C, ${currentWeather!.condition}');
    }

    if (agriAlerts.isNotEmpty) {
      parts.add('${agriAlerts.length} weather alert(s)');
    }

    if (cropPrices.isNotEmpty) {
      final topCrop = cropPrices.entries.first;
      if (topCrop.value.currentPrice != null) {
        parts.add(
            '${topCrop.key}: ₹${topCrop.value.currentPrice!.modalPrice.toStringAsFixed(0)}/q');
      }
    }

    parts.add('Farm Health: ${(farmHealthScore * 100).toStringAsFixed(0)}%');

    return parts.join(' | ');
  }
}

/// Market price data with predictions
class MarketPriceData {
  final MarketPrice? currentPrice;
  final PriceTrendAnalysis trend;
  final List<PricePrediction> predictions;
  final BestTimeToSell? bestTimeToSell;

  MarketPriceData({
    this.currentPrice,
    required this.trend,
    this.predictions = const [],
    this.bestTimeToSell,
  });
}

/// User location
class UserLocation {
  final double latitude;
  final double longitude;

  UserLocation({required this.latitude, required this.longitude});
}

/// Farm insight
class FarmInsight {
  final InsightType type;
  final String title;
  final String description;
  final String? actionable;
  final int priority;

  FarmInsight({
    required this.type,
    required this.title,
    required this.description,
    this.actionable,
    this.priority = 5,
  });
}

enum InsightType { alert, warning, opportunity, action, info }

/// Quick data summary for UI
class QuickDataSummary {
  final String weatherSummary;
  final String marketSummary;
  final int alertCount;
  final double healthScore;
  final List<String> quickActions;
  final DateTime lastUpdated;

  QuickDataSummary({
    required this.weatherSummary,
    required this.marketSummary,
    required this.alertCount,
    required this.healthScore,
    required this.quickActions,
    required this.lastUpdated,
  });

  factory QuickDataSummary.fromSnapshot(FarmDataSnapshot snapshot) {
    String weather = 'Weather data unavailable';
    if (snapshot.currentWeather != null) {
      weather =
          '${snapshot.currentWeather!.temperature.toStringAsFixed(0)}°C, ${snapshot.currentWeather!.condition}';
    }

    String market = 'No crop prices available';
    if (snapshot.cropPrices.isNotEmpty) {
      final entry = snapshot.cropPrices.entries.first;
      if (entry.value.currentPrice != null) {
        market =
            '${entry.key}: ₹${entry.value.currentPrice!.modalPrice.toStringAsFixed(0)}/q';
      }
    }

    final actions = <String>[];
    for (final insight in snapshot.insights.take(3)) {
      if (insight.actionable != null) {
        actions.add(insight.actionable!);
      }
    }

    return QuickDataSummary(
      weatherSummary: weather,
      marketSummary: market,
      alertCount: snapshot.agriAlerts.length,
      healthScore: snapshot.farmHealthScore,
      quickActions: actions,
      lastUpdated: snapshot.timestamp,
    );
  }
}
