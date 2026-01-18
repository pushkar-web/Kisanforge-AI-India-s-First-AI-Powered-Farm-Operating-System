/// KisanForge AI - Soil Monitoring Service
/// Real-time soil health monitoring and analysis

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Comprehensive Soil Monitoring Service
class SoilMonitoringService {
  static final SoilMonitoringService _instance =
      SoilMonitoringService._internal();
  factory SoilMonitoringService() => _instance;
  SoilMonitoringService._internal();

  final _soilDataController = StreamController<SoilReading>.broadcast();
  Stream<SoilReading> get soilDataStream => _soilDataController.stream;

  /// Get current soil health status
  Future<SoilHealthStatus> getSoilHealthStatus(String farmId) async {
    try {
      final box = await Hive.openBox<SoilReading>('soil_readings_$farmId');
      final readings = box.values.toList();

      if (readings.isEmpty) {
        return SoilHealthStatus.noData();
      }

      readings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      final latest = readings.first;
      final avgReadings = _calculateAverages(readings.take(10).toList());

      return SoilHealthStatus(
        currentReading: latest,
        averageReading: avgReadings,
        healthScore: _calculateSoilHealthScore(latest),
        issues: _identifySoilIssues(latest),
        recommendations: _generateSoilRecommendations(latest),
        trends: _calculateTrends(readings),
        lastUpdated: latest.timestamp,
      );
    } catch (e) {
      debugPrint('Soil status error: $e');
      return SoilHealthStatus.noData();
    }
  }

  /// Record new soil reading (from Bluetooth sensor or manual entry)
  Future<void> recordSoilReading({
    required String farmId,
    required double moisture,
    double? ph,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    double? temperature,
    double? electricalConductivity,
    String? source,
  }) async {
    final reading = SoilReading(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      farmId: farmId,
      moisture: moisture,
      ph: ph,
      nitrogen: nitrogen,
      phosphorus: phosphorus,
      potassium: potassium,
      temperature: temperature,
      electricalConductivity: electricalConductivity,
      source: source ?? 'manual',
      timestamp: DateTime.now(),
    );

    try {
      final box = await Hive.openBox<SoilReading>('soil_readings_$farmId');
      await box.put(reading.id, reading);
      _soilDataController.add(reading);
    } catch (e) {
      debugPrint('Error recording soil reading: $e');
    }
  }

  /// Get irrigation recommendation based on soil moisture
  IrrigationRecommendation getIrrigationRecommendation({
    required double currentMoisture,
    required String cropType,
    required String soilType,
    double? temperature,
    double? expectedRainfall,
  }) {
    final optimalRange = _getOptimalMoistureRange(cropType, soilType);
    final currentDeficit = optimalRange['optimal']! - currentMoisture;

    bool shouldIrrigate = currentMoisture < optimalRange['min']!;
    String timing = 'Not required';
    double waterNeeded = 0;
    String method = 'Any';

    // Adjust for expected rainfall
    if (expectedRainfall != null && expectedRainfall > 10) {
      shouldIrrigate = false;
      timing = 'Skip - Rain expected';
    } else if (currentMoisture < optimalRange['critical']!) {
      shouldIrrigate = true;
      timing = 'Immediate - Critical';
      waterNeeded = _calculateWaterNeeded(currentDeficit, soilType);
    } else if (currentMoisture < optimalRange['min']!) {
      shouldIrrigate = true;
      timing = 'Within 24 hours';
      waterNeeded = _calculateWaterNeeded(currentDeficit, soilType);
    }

    // Temperature adjustment
    if (temperature != null && temperature > 35) {
      timing = shouldIrrigate ? 'Early morning or evening' : timing;
      waterNeeded *= 1.2; // Increase by 20%
    }

    // Recommend irrigation method
    if (waterNeeded > 0) {
      method = _recommendIrrigationMethod(soilType, cropType, waterNeeded);
    }

    return IrrigationRecommendation(
      shouldIrrigate: shouldIrrigate,
      timing: timing,
      timingLocal: _getTimingLocal(timing),
      waterNeededLitersPerAcre: waterNeeded,
      recommendedMethod: method,
      currentMoisture: currentMoisture,
      optimalRange: optimalRange,
      reasoningEn: _getIrrigationReasoning(
          shouldIrrigate, currentMoisture, optimalRange),
      reasoningLocal: _getIrrigationReasoningLocal(
          shouldIrrigate, currentMoisture, optimalRange),
    );
  }

  /// Get fertilizer recommendation based on NPK levels
  FertilizerRecommendation getFertilizerRecommendation({
    required String cropType,
    required String growthStage,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    double? ph,
    String? soilType,
  }) {
    final recommendations = <FertilizerItem>[];
    final optimalNPK = _getOptimalNPK(cropType, growthStage);

    // Nitrogen recommendation
    if (nitrogen != null && nitrogen < optimalNPK['nitrogen']! * 0.7) {
      final deficit = optimalNPK['nitrogen']! - nitrogen;
      recommendations.add(FertilizerItem(
        nutrient: 'Nitrogen',
        currentLevel: nitrogen,
        optimalLevel: optimalNPK['nitrogen']!,
        deficitPercent: (deficit / optimalNPK['nitrogen']! * 100),
        fertilizerOptions: _getNitrogenFertilizers(deficit, ph),
        applicationRate: _calculateApplicationRate('N', deficit, soilType),
        applicationMethod:
            'Split application - 50% basal, 25% at 30 days, 25% at 45 days',
        timing: _getNitrogenTiming(growthStage),
        priority: deficit > optimalNPK['nitrogen']! * 0.5 ? 'High' : 'Medium',
      ));
    }

    // Phosphorus recommendation
    if (phosphorus != null && phosphorus < optimalNPK['phosphorus']! * 0.7) {
      final deficit = optimalNPK['phosphorus']! - phosphorus;
      recommendations.add(FertilizerItem(
        nutrient: 'Phosphorus',
        currentLevel: phosphorus,
        optimalLevel: optimalNPK['phosphorus']!,
        deficitPercent: (deficit / optimalNPK['phosphorus']! * 100),
        fertilizerOptions: _getPhosphorusFertilizers(deficit, ph),
        applicationRate: _calculateApplicationRate('P', deficit, soilType),
        applicationMethod: 'Full dose at sowing/transplanting',
        timing: 'Before planting or at early growth',
        priority: deficit > optimalNPK['phosphorus']! * 0.5 ? 'High' : 'Medium',
      ));
    }

    // Potassium recommendation
    if (potassium != null && potassium < optimalNPK['potassium']! * 0.7) {
      final deficit = optimalNPK['potassium']! - potassium;
      recommendations.add(FertilizerItem(
        nutrient: 'Potassium',
        currentLevel: potassium,
        optimalLevel: optimalNPK['potassium']!,
        deficitPercent: (deficit / optimalNPK['potassium']! * 100),
        fertilizerOptions: _getPotassiumFertilizers(deficit),
        applicationRate: _calculateApplicationRate('K', deficit, soilType),
        applicationMethod: 'Split - 50% basal, 50% at flowering',
        timing: _getPotassiumTiming(growthStage),
        priority: deficit > optimalNPK['potassium']! * 0.5 ? 'High' : 'Medium',
      ));
    }

    // pH adjustment
    String? phCorrection;
    if (ph != null) {
      if (ph < 5.5) {
        phCorrection =
            'Apply agricultural lime (2-3 tonnes/hectare) to raise pH';
      } else if (ph > 8.0) {
        phCorrection = 'Apply gypsum or sulfur to lower pH';
      }
    }

    return FertilizerRecommendation(
      cropType: cropType,
      growthStage: growthStage,
      items: recommendations,
      phCorrection: phCorrection,
      organicOptions: _getOrganicAlternatives(recommendations),
      estimatedCostPerAcre: _calculateFertilizerCost(recommendations),
      overallNutrientScore:
          _calculateNutrientScore(nitrogen, phosphorus, potassium, optimalNPK),
    );
  }

  /// Get comprehensive soil analysis for AI context
  Future<String> getSoilContextForAI(String farmId) async {
    final status = await getSoilHealthStatus(farmId);

    if (!status.hasData) {
      return 'No soil data available for this farm. Recommend soil testing.';
    }

    final buffer = StringBuffer();
    buffer.writeln('=== SOIL ANALYSIS ===');
    buffer.writeln('Last Updated: ${status.lastUpdated?.toIso8601String()}');
    buffer.writeln('');

    final reading = status.currentReading!;
    buffer.writeln('Current Readings:');
    buffer.writeln('  Moisture: ${reading.moisture.toStringAsFixed(1)}%');
    if (reading.ph != null)
      buffer.writeln('  pH: ${reading.ph!.toStringAsFixed(1)}');
    if (reading.nitrogen != null)
      buffer.writeln(
          '  Nitrogen (N): ${reading.nitrogen!.toStringAsFixed(1)} kg/ha');
    if (reading.phosphorus != null)
      buffer.writeln(
          '  Phosphorus (P): ${reading.phosphorus!.toStringAsFixed(1)} kg/ha');
    if (reading.potassium != null)
      buffer.writeln(
          '  Potassium (K): ${reading.potassium!.toStringAsFixed(1)} kg/ha');
    if (reading.temperature != null)
      buffer.writeln(
          '  Soil Temperature: ${reading.temperature!.toStringAsFixed(1)}°C');
    buffer.writeln('');

    buffer.writeln(
        'Health Score: ${(status.healthScore * 100).toStringAsFixed(0)}%');
    buffer.writeln('');

    if (status.issues.isNotEmpty) {
      buffer.writeln('Issues Detected:');
      for (final issue in status.issues) {
        buffer.writeln('  - $issue');
      }
      buffer.writeln('');
    }

    if (status.recommendations.isNotEmpty) {
      buffer.writeln('Recommendations:');
      for (final rec in status.recommendations) {
        buffer.writeln('  - $rec');
      }
    }

    return buffer.toString();
  }

  // Private helper methods
  SoilReading _calculateAverages(List<SoilReading> readings) {
    if (readings.isEmpty) {
      return SoilReading.empty();
    }

    double moisture = 0, ph = 0, n = 0, p = 0, k = 0, temp = 0;
    int phCount = 0, nCount = 0, pCount = 0, kCount = 0, tempCount = 0;

    for (final r in readings) {
      moisture += r.moisture;
      if (r.ph != null) {
        ph += r.ph!;
        phCount++;
      }
      if (r.nitrogen != null) {
        n += r.nitrogen!;
        nCount++;
      }
      if (r.phosphorus != null) {
        p += r.phosphorus!;
        pCount++;
      }
      if (r.potassium != null) {
        k += r.potassium!;
        kCount++;
      }
      if (r.temperature != null) {
        temp += r.temperature!;
        tempCount++;
      }
    }

    return SoilReading(
      id: 'average',
      farmId: readings.first.farmId,
      moisture: moisture / readings.length,
      ph: phCount > 0 ? ph / phCount : null,
      nitrogen: nCount > 0 ? n / nCount : null,
      phosphorus: pCount > 0 ? p / pCount : null,
      potassium: kCount > 0 ? k / kCount : null,
      temperature: tempCount > 0 ? temp / tempCount : null,
      timestamp: DateTime.now(),
    );
  }

  double _calculateSoilHealthScore(SoilReading reading) {
    double score = 1.0;

    // Moisture score (ideal: 40-60%)
    if (reading.moisture < 20 || reading.moisture > 80)
      score -= 0.3;
    else if (reading.moisture < 30 || reading.moisture > 70) score -= 0.15;

    // pH score (ideal: 6.0-7.5)
    if (reading.ph != null) {
      if (reading.ph! < 5.0 || reading.ph! > 8.5)
        score -= 0.3;
      else if (reading.ph! < 5.5 || reading.ph! > 8.0) score -= 0.15;
    }

    // NPK scores
    if (reading.nitrogen != null && reading.nitrogen! < 150) score -= 0.1;
    if (reading.phosphorus != null && reading.phosphorus! < 10) score -= 0.1;
    if (reading.potassium != null && reading.potassium! < 120) score -= 0.1;

    return score.clamp(0.0, 1.0);
  }

  List<String> _identifySoilIssues(SoilReading reading) {
    final issues = <String>[];

    if (reading.moisture < 25)
      issues.add('Very low soil moisture - water stress likely');
    else if (reading.moisture < 35)
      issues.add('Low soil moisture - irrigation needed');
    else if (reading.moisture > 75)
      issues.add('Excess moisture - risk of root rot');

    if (reading.ph != null) {
      if (reading.ph! < 5.5)
        issues.add('Acidic soil - may limit nutrient availability');
      else if (reading.ph! > 8.0)
        issues.add('Alkaline soil - iron/zinc deficiency risk');
    }

    if (reading.nitrogen != null && reading.nitrogen! < 150) {
      issues.add('Low nitrogen - apply nitrogen fertilizer');
    }
    if (reading.phosphorus != null && reading.phosphorus! < 10) {
      issues.add('Low phosphorus - apply DAP or SSP');
    }
    if (reading.potassium != null && reading.potassium! < 120) {
      issues.add('Low potassium - apply MOP');
    }

    return issues;
  }

  List<String> _generateSoilRecommendations(SoilReading reading) {
    final recs = <String>[];

    if (reading.moisture < 35) {
      recs.add('Irrigate within 24 hours using drip irrigation for efficiency');
    }
    if (reading.moisture > 70) {
      recs.add('Improve drainage, avoid irrigation for 2-3 days');
    }

    if (reading.ph != null && reading.ph! < 6.0) {
      recs.add('Apply lime @ 2 tonnes/hectare to correct acidity');
    }
    if (reading.ph != null && reading.ph! > 7.5) {
      recs.add('Add organic matter and gypsum to manage alkalinity');
    }

    if (reading.nitrogen != null && reading.nitrogen! < 200) {
      recs.add('Apply urea @ 50 kg/acre in split doses');
    }
    if (reading.phosphorus != null && reading.phosphorus! < 15) {
      recs.add('Apply DAP @ 25 kg/acre as basal dose');
    }

    if (recs.isEmpty) {
      recs.add(
          'Soil parameters are within optimal range - maintain current practices');
    }

    return recs;
  }

  Map<String, double> _calculateTrends(List<SoilReading> readings) {
    if (readings.length < 3) return {};

    final recent = readings.take(3).toList();
    final older = readings.skip(3).take(3).toList();

    if (older.isEmpty) return {};

    final recentAvg = _calculateAverages(recent);
    final olderAvg = _calculateAverages(older);

    return {
      'moisture':
          ((recentAvg.moisture - olderAvg.moisture) / olderAvg.moisture * 100),
      if (recentAvg.ph != null && olderAvg.ph != null)
        'ph': ((recentAvg.ph! - olderAvg.ph!) / olderAvg.ph! * 100),
    };
  }

  Map<String, double> _getOptimalMoistureRange(
      String cropType, String soilType) {
    // Adjust based on soil type
    double adjustment = 0;
    switch (soilType.toLowerCase()) {
      case 'sandy':
        adjustment = -10; // Sandy soil drains faster
        break;
      case 'clay':
        adjustment = 10; // Clay retains more water
        break;
    }

    switch (cropType.toLowerCase()) {
      case 'rice':
      case 'paddy':
        return {
          'critical': 50 + adjustment,
          'min': 60 + adjustment,
          'optimal': 75 + adjustment,
          'max': 90
        };
      case 'wheat':
        return {
          'critical': 25 + adjustment,
          'min': 35 + adjustment,
          'optimal': 50 + adjustment,
          'max': 65
        };
      case 'cotton':
        return {
          'critical': 20 + adjustment,
          'min': 30 + adjustment,
          'optimal': 45 + adjustment,
          'max': 60
        };
      case 'sugarcane':
        return {
          'critical': 40 + adjustment,
          'min': 50 + adjustment,
          'optimal': 65 + adjustment,
          'max': 80
        };
      default:
        return {
          'critical': 25 + adjustment,
          'min': 35 + adjustment,
          'optimal': 50 + adjustment,
          'max': 70
        };
    }
  }

  double _calculateWaterNeeded(double deficit, String soilType) {
    // Base calculation: liters per acre
    double baseLiters = deficit * 100; // Rough conversion

    // Adjust for soil type
    switch (soilType.toLowerCase()) {
      case 'sandy':
        return baseLiters * 1.3; // Sandy needs more frequent, less water
      case 'clay':
        return baseLiters * 0.8; // Clay retains water longer
      default:
        return baseLiters;
    }
  }

  String _recommendIrrigationMethod(
      String soilType, String cropType, double waterNeeded) {
    if (cropType.toLowerCase() == 'rice') return 'Flood irrigation';
    if (waterNeeded < 2000) return 'Drip irrigation';
    if (soilType.toLowerCase() == 'sandy')
      return 'Drip or sprinkler irrigation';
    return 'Furrow irrigation';
  }

  String _getTimingLocal(String timing) {
    switch (timing) {
      case 'Immediate - Critical':
        return 'तातडीने - गंभीर';
      case 'Within 24 hours':
        return '२४ तासांत';
      case 'Not required':
        return 'आवश्यक नाही';
      case 'Skip - Rain expected':
        return 'सोडा - पाऊस अपेक्षित';
      default:
        return timing;
    }
  }

  String _getIrrigationReasoning(
      bool shouldIrrigate, double current, Map<String, double> optimal) {
    if (!shouldIrrigate) {
      return 'Soil moisture at ${current.toStringAsFixed(0)}% is adequate (optimal: ${optimal['min']?.toStringAsFixed(0)}-${optimal['max']?.toStringAsFixed(0)}%)';
    }
    return 'Soil moisture at ${current.toStringAsFixed(0)}% is below optimal ${optimal['optimal']?.toStringAsFixed(0)}%. Irrigation recommended.';
  }

  String _getIrrigationReasoningLocal(
      bool shouldIrrigate, double current, Map<String, double> optimal) {
    if (!shouldIrrigate) {
      return 'जमिनीतील ओलावा ${current.toStringAsFixed(0)}% पुरेसा आहे';
    }
    return 'जमिनीतील ओलावा ${current.toStringAsFixed(0)}% कमी आहे. सिंचन आवश्यक.';
  }

  Map<String, double> _getOptimalNPK(String cropType, String growthStage) {
    // Values in kg/ha
    switch (cropType.toLowerCase()) {
      case 'wheat':
        return {'nitrogen': 280, 'phosphorus': 25, 'potassium': 160};
      case 'rice':
        return {'nitrogen': 260, 'phosphorus': 20, 'potassium': 140};
      case 'cotton':
        return {'nitrogen': 240, 'phosphorus': 30, 'potassium': 180};
      case 'sugarcane':
        return {'nitrogen': 300, 'phosphorus': 35, 'potassium': 200};
      case 'soybean':
        return {'nitrogen': 180, 'phosphorus': 28, 'potassium': 150};
      default:
        return {'nitrogen': 250, 'phosphorus': 25, 'potassium': 150};
    }
  }

  List<String> _getNitrogenFertilizers(double deficit, double? ph) {
    final options = <String>[];

    if (ph != null && ph < 6.5) {
      options.add('Calcium Ammonium Nitrate (CAN) - good for acidic soils');
    }
    options.add('Urea (46% N) - most economical');
    options.add('DAP (18% N + 46% P) - if phosphorus also needed');
    if (deficit > 80) {
      options.add('Ammonium Sulphate - for severe deficiency');
    }

    return options;
  }

  List<String> _getPhosphorusFertilizers(double deficit, double? ph) {
    final options = <String>[];

    if (ph != null && ph < 6.5) {
      options.add('Rock Phosphate - releases slowly in acidic soil');
    }
    options.add('Single Super Phosphate (SSP) - 16% P, also adds sulphur');
    options.add('DAP (46% P + 18% N) - high concentration');

    return options;
  }

  List<String> _getPotassiumFertilizers(double deficit) {
    return [
      'Muriate of Potash (MOP) - 60% K, most common',
      'Sulphate of Potash (SOP) - for chloride-sensitive crops',
      'Wood ash - organic alternative',
    ];
  }

  String _calculateApplicationRate(
      String nutrient, double deficit, String? soilType) {
    double rate = deficit * 0.5; // Simplified calculation
    String unit = 'kg/acre';

    switch (nutrient) {
      case 'N':
        rate = deficit / 0.46 * 0.5; // Convert to urea equivalent
        return '${rate.toStringAsFixed(0)} $unit of Urea';
      case 'P':
        rate = deficit / 0.46 * 0.5;
        return '${rate.toStringAsFixed(0)} $unit of DAP';
      case 'K':
        rate = deficit / 0.60 * 0.5;
        return '${rate.toStringAsFixed(0)} $unit of MOP';
      default:
        return '${rate.toStringAsFixed(0)} $unit';
    }
  }

  String _getNitrogenTiming(String growthStage) {
    switch (growthStage.toLowerCase()) {
      case 'germination':
      case 'seedling':
        return 'Apply basal dose now, next dose at tillering';
      case 'vegetative':
        return 'Apply second split dose';
      case 'flowering':
        return 'Final dose before flowering';
      default:
        return 'Split application recommended';
    }
  }

  String _getPotassiumTiming(String growthStage) {
    switch (growthStage.toLowerCase()) {
      case 'germination':
      case 'seedling':
        return 'Apply 50% as basal dose';
      case 'flowering':
        return 'Apply remaining 50% now';
      default:
        return 'Apply based on growth stage';
    }
  }

  List<String> _getOrganicAlternatives(List<FertilizerItem> items) {
    final alternatives = <String>[];

    for (final item in items) {
      switch (item.nutrient) {
        case 'Nitrogen':
          alternatives.add('Compost/FYM: 5-10 tonnes/acre');
          alternatives.add('Green manure: Dhaincha/Sesbania');
          alternatives.add('Vermicompost: 2-3 tonnes/acre');
          break;
        case 'Phosphorus':
          alternatives.add('Bone meal: 50-100 kg/acre');
          alternatives.add('Rock phosphate with PSB');
          break;
        case 'Potassium':
          alternatives.add('Wood ash: 200-300 kg/acre');
          alternatives.add('Banana stem compost');
          break;
      }
    }

    return alternatives.toSet().toList();
  }

  double _calculateFertilizerCost(List<FertilizerItem> items) {
    // Rough cost estimates in INR per acre
    double total = 0;
    for (final item in items) {
      switch (item.nutrient) {
        case 'Nitrogen':
          total += 800; // Urea cost
          break;
        case 'Phosphorus':
          total += 1200; // DAP cost
          break;
        case 'Potassium':
          total += 600; // MOP cost
          break;
      }
    }
    return total;
  }

  double _calculateNutrientScore(
      double? n, double? p, double? k, Map<String, double> optimal) {
    double score = 0;
    int count = 0;

    if (n != null) {
      score += (n / optimal['nitrogen']!).clamp(0, 1);
      count++;
    }
    if (p != null) {
      score += (p / optimal['phosphorus']!).clamp(0, 1);
      count++;
    }
    if (k != null) {
      score += (k / optimal['potassium']!).clamp(0, 1);
      count++;
    }

    return count > 0 ? score / count : 0.5;
  }

  void dispose() {
    _soilDataController.close();
  }
}

// Data Classes
class SoilReading {
  final String id;
  final String farmId;
  final double moisture;
  final double? ph;
  final double? nitrogen;
  final double? phosphorus;
  final double? potassium;
  final double? temperature;
  final double? electricalConductivity;
  final String? source;
  final DateTime timestamp;

  SoilReading({
    required this.id,
    required this.farmId,
    required this.moisture,
    this.ph,
    this.nitrogen,
    this.phosphorus,
    this.potassium,
    this.temperature,
    this.electricalConductivity,
    this.source,
    required this.timestamp,
  });

  factory SoilReading.empty() => SoilReading(
        id: '',
        farmId: '',
        moisture: 0,
        timestamp: DateTime.now(),
      );
}

class SoilHealthStatus {
  final SoilReading? currentReading;
  final SoilReading? averageReading;
  final double healthScore;
  final List<String> issues;
  final List<String> recommendations;
  final Map<String, double> trends;
  final DateTime? lastUpdated;
  final bool hasData;

  SoilHealthStatus({
    this.currentReading,
    this.averageReading,
    this.healthScore = 0.5,
    this.issues = const [],
    this.recommendations = const [],
    this.trends = const {},
    this.lastUpdated,
    this.hasData = true,
  });

  factory SoilHealthStatus.noData() => SoilHealthStatus(
        healthScore: 0,
        hasData: false,
      );
}

class IrrigationRecommendation {
  final bool shouldIrrigate;
  final String timing;
  final String timingLocal;
  final double waterNeededLitersPerAcre;
  final String recommendedMethod;
  final double currentMoisture;
  final Map<String, double> optimalRange;
  final String reasoningEn;
  final String reasoningLocal;

  IrrigationRecommendation({
    required this.shouldIrrigate,
    required this.timing,
    required this.timingLocal,
    required this.waterNeededLitersPerAcre,
    required this.recommendedMethod,
    required this.currentMoisture,
    required this.optimalRange,
    required this.reasoningEn,
    required this.reasoningLocal,
  });
}

class FertilizerRecommendation {
  final String cropType;
  final String growthStage;
  final List<FertilizerItem> items;
  final String? phCorrection;
  final List<String> organicOptions;
  final double estimatedCostPerAcre;
  final double overallNutrientScore;

  FertilizerRecommendation({
    required this.cropType,
    required this.growthStage,
    required this.items,
    this.phCorrection,
    this.organicOptions = const [],
    this.estimatedCostPerAcre = 0,
    this.overallNutrientScore = 0.5,
  });
}

class FertilizerItem {
  final String nutrient;
  final double currentLevel;
  final double optimalLevel;
  final double deficitPercent;
  final List<String> fertilizerOptions;
  final String applicationRate;
  final String applicationMethod;
  final String timing;
  final String priority;

  FertilizerItem({
    required this.nutrient,
    required this.currentLevel,
    required this.optimalLevel,
    required this.deficitPercent,
    required this.fertilizerOptions,
    required this.applicationRate,
    required this.applicationMethod,
    required this.timing,
    required this.priority,
  });
}
