/// KisanForge AI - Dashboard Provider
/// State management for dashboard screen

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/models.dart';
import '../../../../core/di/injection.dart';

/// Dashboard state
class DashboardState {
  final bool isLoading;
  final String? error;
  final String? selectedFarmId;
  final List<Farm> farms;
  final WeatherData? currentWeather;
  final List<CropHealth> recentCropHealth;
  final List<AdvisorAlert> todayAlerts;
  final List<Map<String, dynamic>> yieldPredictions;
  final double totalAreaAcres;
  final int activeCropsCount;
  final double expectedYieldQuintal;
  final double estimatedRevenue;
  final int pendingSyncCount;

  const DashboardState({
    this.isLoading = false,
    this.error,
    this.selectedFarmId,
    this.farms = const [],
    this.currentWeather,
    this.recentCropHealth = const [],
    this.todayAlerts = const [],
    this.yieldPredictions = const [],
    this.totalAreaAcres = 0,
    this.activeCropsCount = 0,
    this.expectedYieldQuintal = 0,
    this.estimatedRevenue = 0,
    this.pendingSyncCount = 0,
  });

  DashboardState copyWith({
    bool? isLoading,
    String? error,
    String? selectedFarmId,
    List<Farm>? farms,
    WeatherData? currentWeather,
    List<CropHealth>? recentCropHealth,
    List<AdvisorAlert>? todayAlerts,
    List<Map<String, dynamic>>? yieldPredictions,
    double? totalAreaAcres,
    int? activeCropsCount,
    double? expectedYieldQuintal,
    double? estimatedRevenue,
    int? pendingSyncCount,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedFarmId: selectedFarmId ?? this.selectedFarmId,
      farms: farms ?? this.farms,
      currentWeather: currentWeather ?? this.currentWeather,
      recentCropHealth: recentCropHealth ?? this.recentCropHealth,
      todayAlerts: todayAlerts ?? this.todayAlerts,
      yieldPredictions: yieldPredictions ?? this.yieldPredictions,
      totalAreaAcres: totalAreaAcres ?? this.totalAreaAcres,
      activeCropsCount: activeCropsCount ?? this.activeCropsCount,
      expectedYieldQuintal: expectedYieldQuintal ?? this.expectedYieldQuintal,
      estimatedRevenue: estimatedRevenue ?? this.estimatedRevenue,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
    );
  }
}

/// Dashboard notifier
class DashboardNotifier extends StateNotifier<DashboardState> {
  final Ref _ref;

  DashboardNotifier(this._ref) : super(const DashboardState());

  /// Load all dashboard data
  Future<void> loadDashboardData() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Load farms from local storage
      final hiveStorage = _ref.read(hiveStorageProvider);
      List<Farm> farms = await hiveStorage.getAllFarms();

      // If no farms exist, create demo data
      if (farms.isEmpty) {
        farms = _createDemoFarms();
      }

      // Calculate stats
      final totalArea = farms.fold<double>(0, (sum, f) => sum + f.areaInAcres);
      final activeCrops = farms.expand((f) => f.currentCrops).toSet().length;

      // Get recent crop health records
      List<CropHealth> cropHealth =
          await hiveStorage.getRecentCropHealth(limit: 5);

      // If no crop health records, create demo data
      if (cropHealth.isEmpty) {
        cropHealth = _createDemoCropHealth(farms);
      }

      // Get pending sync count
      final syncCount = await hiveStorage.getSyncQueueCount();

      // Generate mock data for MVP
      final mockYieldPredictions = _generateMockYieldPredictions(farms);
      final mockAlerts = _generateMockAlerts(farms);
      final mockWeather = _generateMockWeather();

      // Calculate expected yield and revenue
      double expectedYield = 0;
      double expectedRevenue = 0;
      for (final prediction in mockYieldPredictions) {
        expectedYield += (prediction['yield'] as num).toDouble();
        expectedRevenue += (prediction['revenue'] as num).toDouble();
      }

      state = state.copyWith(
        isLoading: false,
        farms: farms,
        selectedFarmId: farms.isNotEmpty ? farms.first.id : null,
        totalAreaAcres: totalArea,
        activeCropsCount: activeCrops,
        recentCropHealth: cropHealth,
        yieldPredictions: mockYieldPredictions,
        todayAlerts: mockAlerts,
        currentWeather: mockWeather,
        expectedYieldQuintal: expectedYield,
        estimatedRevenue: expectedRevenue,
        pendingSyncCount: syncCount,
      );
    } catch (e) {
      // On error, still show demo data
      final demoFarms = _createDemoFarms();
      final demoHealth = _createDemoCropHealth(demoFarms);
      final demoYield = _generateMockYieldPredictions(demoFarms);
      final demoAlerts = _generateMockAlerts(demoFarms);
      final demoWeather = _generateMockWeather();

      double expectedYield = 0;
      double expectedRevenue = 0;
      for (final prediction in demoYield) {
        expectedYield += (prediction['yield'] as num).toDouble();
        expectedRevenue += (prediction['revenue'] as num).toDouble();
      }

      state = state.copyWith(
        isLoading: false,
        error: null, // Don't show error, show demo data instead
        farms: demoFarms,
        selectedFarmId: demoFarms.first.id,
        totalAreaAcres:
            demoFarms.fold<double>(0, (sum, f) => sum + f.areaInAcres),
        activeCropsCount:
            demoFarms.expand((f) => f.currentCrops).toSet().length,
        recentCropHealth: demoHealth,
        yieldPredictions: demoYield,
        todayAlerts: demoAlerts,
        currentWeather: demoWeather,
        expectedYieldQuintal: expectedYield,
        estimatedRevenue: expectedRevenue,
        pendingSyncCount: 0,
      );
    }
  }

  /// Create demo farms for users who haven't added real farms
  List<Farm> _createDemoFarms() {
    final now = DateTime.now();
    return [
      Farm(
        id: 'demo_farm_1',
        userId: 'demo_user',
        name: 'Demo Farm (डेमो शेत)',
        areaInAcres: 5.5,
        location: GeoLocation(
          latitude: 19.0760,
          longitude: 72.8777,
          address: 'Demo Village, Pune, Maharashtra, India',
        ),
        village: 'Demo Village',
        district: 'Pune',
        state: 'Maharashtra',
        soilType: 'black_soil',
        irrigationType: 'drip',
        currentCrops: ['Soybean', 'Cotton'],
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: now,
      ),
      Farm(
        id: 'demo_farm_2',
        userId: 'demo_user',
        name: 'Second Plot (दुसरा प्लॉट)',
        areaInAcres: 3.2,
        location: GeoLocation(
          latitude: 19.0860,
          longitude: 72.8877,
          address: 'Demo Village, Pune, Maharashtra, India',
        ),
        village: 'Demo Village',
        district: 'Pune',
        state: 'Maharashtra',
        soilType: 'red_soil',
        irrigationType: 'sprinkler',
        currentCrops: ['Onion'],
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
    ];
  }

  /// Create demo crop health records
  List<CropHealth> _createDemoCropHealth(List<Farm> farms) {
    if (farms.isEmpty) return [];
    final now = DateTime.now();

    return [
      CropHealth(
        id: 'demo_health_1',
        farmId: farms.first.id,
        userId: 'demo_user',
        cropName: 'Soybean',
        imageLocalPath: '',
        status: 'healthy',
        capturedAt: now.subtract(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      CropHealth(
        id: 'demo_health_2',
        farmId: farms.first.id,
        userId: 'demo_user',
        cropName: 'Cotton',
        imageLocalPath: '',
        status: 'warning',
        capturedAt: now.subtract(const Duration(days: 5)),
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now,
      ),
    ];
  }

  /// Select a farm
  void selectFarm(String farmId) {
    state = state.copyWith(selectedFarmId: farmId);
    // Reload data for selected farm
    loadDashboardData();
  }

  /// Mark alert as complete
  Future<void> markAlertComplete(String alertId) async {
    final updatedAlerts = state.todayAlerts
        .map((a) => a.id == alertId ? a.copyWith(isCompleted: true) : a)
        .toList();
    state = state.copyWith(todayAlerts: updatedAlerts);
  }

  /// Generate mock yield predictions for MVP
  List<Map<String, dynamic>> _generateMockYieldPredictions(List<Farm> farms) {
    final predictions = <Map<String, dynamic>>[];

    for (final farm in farms) {
      for (final crop in farm.currentCrops) {
        final yieldPerAcre = _getExpectedYield(crop);
        final pricePerQuintal = _getExpectedPrice(crop);
        final totalYield = yieldPerAcre * farm.areaInAcres;

        predictions.add({
          'farmId': farm.id,
          'farmName': farm.name,
          'cropName': crop,
          'yield': totalYield,
          'yieldPerAcre': yieldPerAcre,
          'price': pricePerQuintal,
          'revenue': totalYield * pricePerQuintal,
          'confidence': 0.78,
          'trend': 'up',
        });
      }
    }

    return predictions;
  }

  /// Generate mock alerts for MVP
  List<AdvisorAlert> _generateMockAlerts(List<Farm> farms) {
    final now = DateTime.now();
    final alerts = <AdvisorAlert>[];

    if (farms.isEmpty) return alerts;

    alerts.addAll([
      AdvisorAlert(
        id: '1',
        farmId: farms.first.id,
        userId: farms.first.userId,
        alertType: 'irrigation',
        priority: 'high',
        title: 'Irrigation Required',
        titleLocal: 'सिंचन आवश्यक',
        message:
            'Soil moisture is below optimal level. Consider irrigating today.',
        messageLocal: 'मातीतील ओलावा कमी आहे. आज सिंचन करा.',
        actionRequired: 'Irrigate cotton field',
        actionRequiredLocal: 'कापूस शेतात सिंचन करा',
        scheduledFor: now,
        createdAt: now.subtract(const Duration(hours: 2)),
        expiresAt: now.add(const Duration(hours: 24)),
      ),
      AdvisorAlert(
        id: '2',
        farmId: farms.first.id,
        userId: farms.first.userId,
        alertType: 'fertilizer',
        priority: 'medium',
        title: 'Fertilizer Application',
        titleLocal: 'खत वापर',
        message: 'Apply DAP fertilizer for better growth.',
        messageLocal: 'चांगल्या वाढीसाठी DAP खत द्या.',
        actionRequired: 'Apply 50kg DAP per acre',
        actionRequiredLocal: 'एकरी 50 किलो DAP द्या',
        scheduledFor: now.add(const Duration(days: 1)),
        createdAt: now,
        expiresAt: now.add(const Duration(days: 3)),
      ),
      AdvisorAlert(
        id: '3',
        farmId: farms.first.id,
        userId: farms.first.userId,
        alertType: 'weather',
        priority: 'low',
        title: 'Weather Update',
        titleLocal: 'हवामान अपडेट',
        message: 'Light rain expected tomorrow. Plan activities accordingly.',
        messageLocal: 'उद्या हलका पाऊस अपेक्षित. त्यानुसार नियोजन करा.',
        scheduledFor: now.add(const Duration(days: 1)),
        createdAt: now,
        expiresAt: now.add(const Duration(days: 2)),
      ),
    ]);

    return alerts;
  }

  /// Generate mock weather for MVP
  WeatherData _generateMockWeather() {
    return WeatherData(
      id: 'weather_1',
      farmId: 'farm_1',
      temperature: 32,
      humidity: 65,
      rainfall: 0,
      windSpeed: 12,
      condition: 'Partly Cloudy',
      conditionLocal: 'अंशतः ढगाळ',
      iconCode: '02d',
      forecastDate: DateTime.now(),
      minTemp: 24,
      maxTemp: 35,
      soilMoisture: 45,
      farmingAdvice: 'Good conditions for field work',
      farmingAdviceLocal: 'शेतीच्या कामासाठी चांगली परिस्थिती',
      fetchedAt: DateTime.now(),
    );
  }

  double _getExpectedYield(String crop) {
    final yields = {
      'cotton': 8.5,
      'soybean': 12.0,
      'sugarcane': 450.0,
      'onion': 120.0,
      'wheat': 22.0,
      'rice': 25.0,
    };
    return yields[crop.toLowerCase()] ?? 15.0;
  }

  double _getExpectedPrice(String crop) {
    final prices = {
      'cotton': 6500.0,
      'soybean': 4200.0,
      'sugarcane': 3100.0,
      'onion': 1800.0,
      'wheat': 2200.0,
      'rice': 2100.0,
    };
    return prices[crop.toLowerCase()] ?? 3000.0;
  }
}

/// Dashboard provider
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(ref);
});
