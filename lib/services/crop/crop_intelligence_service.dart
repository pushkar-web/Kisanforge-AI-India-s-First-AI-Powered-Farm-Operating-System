/// KisanForge AI - Crop Intelligence Service
/// Comprehensive crop tracking, growth stages, and AI recommendations

/// Crop Intelligence Service for growth tracking and recommendations
class CropIntelligenceService {
  static final CropIntelligenceService _instance =
      CropIntelligenceService._internal();
  factory CropIntelligenceService() => _instance;
  CropIntelligenceService._internal();

  /// Get crop growth stage information
  CropGrowthInfo getCropGrowthStage(String cropName, DateTime sowingDate) {
    final daysSinceSowing = DateTime.now().difference(sowingDate).inDays;
    final cropData = _cropDatabase[cropName.toLowerCase()] ?? _defaultCropData;

    GrowthStage currentStage = GrowthStage.germination;
    int daysInStage = 0;
    int daysToNextStage = 0;

    int accumulatedDays = 0;
    for (final stage in cropData.stages) {
      if (daysSinceSowing <= accumulatedDays + stage.durationDays) {
        currentStage = stage.stage;
        daysInStage = daysSinceSowing - accumulatedDays;
        daysToNextStage = stage.durationDays - daysInStage;
        break;
      }
      accumulatedDays += stage.durationDays;
    }

    return CropGrowthInfo(
      cropName: cropName,
      sowingDate: sowingDate,
      daysSinceSowing: daysSinceSowing,
      currentStage: currentStage,
      daysInCurrentStage: daysInStage,
      daysToNextStage: daysToNextStage,
      expectedHarvestDate: sowingDate.add(Duration(days: cropData.totalDays)),
      daysToHarvest: cropData.totalDays - daysSinceSowing,
      growthPercentage:
          (daysSinceSowing / cropData.totalDays * 100).clamp(0, 100),
      waterRequirement: _getWaterRequirement(currentStage, cropData),
      nutrientNeeds: _getNutrientNeeds(currentStage, cropData),
      currentActivities: _getCurrentActivities(currentStage, cropData),
      alerts: _getGrowthAlerts(currentStage, daysSinceSowing, cropData),
    );
  }

  /// Get comprehensive crop recommendations
  CropRecommendations getRecommendations({
    required String cropName,
    required DateTime sowingDate,
    required String soilType,
    double? soilPH,
    double? soilMoisture,
    double? temperature,
    double? humidity,
  }) {
    final growthInfo = getCropGrowthStage(cropName, sowingDate);
    final recommendations = <CropRecommendation>[];

    // Irrigation recommendations
    recommendations.add(_getIrrigationRecommendation(
      growthInfo.currentStage,
      soilMoisture ?? 50,
      temperature ?? 25,
    ));

    // Fertilizer recommendations
    recommendations.add(_getFertilizerRecommendation(
      cropName,
      growthInfo.currentStage,
      soilType,
      soilPH,
    ));

    // Pest & disease prevention
    recommendations.addAll(_getPestRecommendations(
      cropName,
      growthInfo.currentStage,
      humidity ?? 50,
      temperature ?? 25,
    ));

    // Weather-based recommendations
    if (temperature != null) {
      if (temperature > 38) {
        recommendations.add(CropRecommendation(
          type: RecommendationType.protection,
          title: 'Heat Stress Protection',
          titleLocal: 'उष्णतेपासून संरक्षण',
          description:
              'High temperature detected. Apply mulching and increase irrigation.',
          descriptionLocal: 'जास्त तापमान आढळले. आच्छादन लावा आणि पाणी वाढवा.',
          priority: RecommendationPriority.high,
          timing: 'Immediate',
          estimatedCost: 500,
          icon: '☀️',
        ));
      }
      if (temperature < 10 && cropName.toLowerCase() != 'wheat') {
        recommendations.add(CropRecommendation(
          type: RecommendationType.protection,
          title: 'Cold Protection',
          titleLocal: 'थंडीपासून संरक्षण',
          description:
              'Cold weather expected. Cover sensitive crops with plastic sheets.',
          descriptionLocal:
              'थंड हवामान अपेक्षित. संवेदनशील पिके प्लास्टिकने झाका.',
          priority: RecommendationPriority.high,
          timing: 'Before sunset',
          estimatedCost: 200,
          icon: '❄️',
        ));
      }
    }

    // Sort by priority
    recommendations
        .sort((a, b) => a.priority.index.compareTo(b.priority.index));

    return CropRecommendations(
      growthInfo: growthInfo,
      recommendations: recommendations,
      overallHealthScore: _calculateHealthScore(recommendations),
      nextMajorActivity:
          _getNextMajorActivity(growthInfo.currentStage, cropName),
    );
  }

  /// Get pest and disease risk assessment
  PestDiseaseRisk getPestDiseaseRisk({
    required String cropName,
    required GrowthStage currentStage,
    required double humidity,
    required double temperature,
    String? recentRainfall,
  }) {
    final risks = <PestRisk>[];
    final cropRisks = _pestDiseaseDatabase[cropName.toLowerCase()] ?? [];

    for (final risk in cropRisks) {
      double riskScore = 0;

      // Check if stage is susceptible
      if (risk.susceptibleStages.contains(currentStage)) {
        riskScore += 0.3;
      }

      // Check humidity conditions
      if (humidity >= risk.favorableHumidityMin &&
          humidity <= risk.favorableHumidityMax) {
        riskScore += 0.3;
      }

      // Check temperature conditions
      if (temperature >= risk.favorableTempMin &&
          temperature <= risk.favorableTempMax) {
        riskScore += 0.3;
      }

      // Recent rainfall increases fungal risk
      if (recentRainfall == 'heavy' && risk.type == PestType.fungal) {
        riskScore += 0.2;
      }

      if (riskScore > 0.3) {
        risks.add(PestRisk(
          name: risk.name,
          nameLocal: risk.nameLocal,
          type: risk.type,
          riskLevel: riskScore > 0.7
              ? RiskLevel.high
              : riskScore > 0.5
                  ? RiskLevel.medium
                  : RiskLevel.low,
          riskScore: riskScore,
          symptoms: risk.symptoms,
          prevention: risk.prevention,
          organicTreatment: risk.organicTreatment,
          chemicalTreatment: risk.chemicalTreatment,
          estimatedLossIfUntreated: risk.potentialLoss,
        ));
      }
    }

    risks.sort((a, b) => b.riskScore.compareTo(a.riskScore));

    return PestDiseaseRisk(
      cropName: cropName,
      overallRisk: risks.isEmpty ? RiskLevel.low : risks.first.riskLevel,
      risks: risks,
      preventiveMeasures: _getPreventiveMeasures(cropName, currentStage),
    );
  }

  /// Get soil health recommendations
  SoilHealthReport getSoilHealthReport({
    required String soilType,
    double? pH,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    double? organicCarbon,
    double? moisture,
  }) {
    final issues = <SoilIssue>[];
    final recommendations = <String>[];
    double healthScore = 100;

    // pH analysis
    if (pH != null) {
      if (pH < 5.5) {
        issues.add(SoilIssue(
          type: 'Acidic Soil',
          severity: SoilIssueSeverity.high,
          description:
              'Soil is too acidic (pH $pH). This limits nutrient availability.',
          solution: 'Apply agricultural lime (2-4 quintals/acre) to raise pH.',
        ));
        healthScore -= 20;
      } else if (pH > 8.0) {
        issues.add(SoilIssue(
          type: 'Alkaline Soil',
          severity: SoilIssueSeverity.medium,
          description:
              'Soil is alkaline (pH $pH). Iron and zinc may be deficient.',
          solution: 'Apply gypsum and organic matter to lower pH.',
        ));
        healthScore -= 15;
      }
    }

    // NPK analysis
    if (nitrogen != null && nitrogen < 200) {
      issues.add(SoilIssue(
        type: 'Low Nitrogen',
        severity:
            nitrogen < 100 ? SoilIssueSeverity.high : SoilIssueSeverity.medium,
        description: 'Nitrogen level ($nitrogen kg/ha) is below optimal.',
        solution: 'Apply urea (50-75 kg/acre) or use green manure crops.',
      ));
      healthScore -= nitrogen < 100 ? 20 : 10;
    }

    if (phosphorus != null && phosphorus < 15) {
      issues.add(SoilIssue(
        type: 'Low Phosphorus',
        severity:
            phosphorus < 8 ? SoilIssueSeverity.high : SoilIssueSeverity.medium,
        description: 'Phosphorus level ($phosphorus kg/ha) is low.',
        solution: 'Apply DAP or SSP before sowing.',
      ));
      healthScore -= phosphorus < 8 ? 15 : 8;
    }

    if (potassium != null && potassium < 150) {
      issues.add(SoilIssue(
        type: 'Low Potassium',
        severity:
            potassium < 100 ? SoilIssueSeverity.medium : SoilIssueSeverity.low,
        description: 'Potassium level ($potassium kg/ha) needs improvement.',
        solution: 'Apply MOP (25-30 kg/acre) for better fruit quality.',
      ));
      healthScore -= potassium < 100 ? 10 : 5;
    }

    // Organic carbon
    if (organicCarbon != null && organicCarbon < 0.5) {
      issues.add(SoilIssue(
        type: 'Low Organic Matter',
        severity: SoilIssueSeverity.high,
        description: 'Organic carbon ($organicCarbon%) is very low.',
        solution:
            'Add FYM (5-10 tons/acre) or compost. Practice crop rotation with legumes.',
      ));
      healthScore -= 15;
    }

    // Moisture
    if (moisture != null) {
      if (moisture < 30) {
        recommendations.add('Soil moisture is low. Irrigate soon.');
      } else if (moisture > 80) {
        recommendations.add('Soil is waterlogged. Ensure proper drainage.');
      }
    }

    // Soil type specific recommendations
    recommendations.addAll(_getSoilTypeRecommendations(soilType));

    return SoilHealthReport(
      soilType: soilType,
      healthScore: healthScore.clamp(0, 100),
      pH: pH,
      npk: NPKLevels(
          nitrogen: nitrogen, phosphorus: phosphorus, potassium: potassium),
      organicCarbon: organicCarbon,
      moisture: moisture,
      issues: issues,
      recommendations: recommendations,
      suggestedCrops: _getSuggestedCrops(soilType, pH),
    );
  }

  // Private helper methods

  WaterRequirement _getWaterRequirement(GrowthStage stage, CropData cropData) {
    final baseRequirement = cropData.baseWaterMM;
    double multiplier = 1.0;
    String frequency = 'Every 3-5 days';

    switch (stage) {
      case GrowthStage.germination:
        multiplier = 0.6;
        frequency = 'Light irrigation every 2-3 days';
        break;
      case GrowthStage.vegetative:
        multiplier = 1.0;
        frequency = 'Every 4-5 days';
        break;
      case GrowthStage.flowering:
        multiplier = 1.3;
        frequency = 'Critical - every 3-4 days';
        break;
      case GrowthStage.fruitDevelopment:
        multiplier = 1.2;
        frequency = 'Every 3-4 days';
        break;
      case GrowthStage.maturation:
        multiplier = 0.5;
        frequency = 'Reduce - every 7-10 days';
        break;
      case GrowthStage.harvest:
        multiplier = 0.2;
        frequency = 'Stop 7-10 days before harvest';
        break;
    }

    return WaterRequirement(
      amountMM: baseRequirement * multiplier,
      frequency: frequency,
      isCritical: stage == GrowthStage.flowering,
    );
  }

  NutrientNeeds _getNutrientNeeds(GrowthStage stage, CropData cropData) {
    switch (stage) {
      case GrowthStage.germination:
        return NutrientNeeds(
          nitrogen: 'Low',
          phosphorus: 'High (for root development)',
          potassium: 'Medium',
          recommendation: 'Apply DAP as basal dose',
        );
      case GrowthStage.vegetative:
        return NutrientNeeds(
          nitrogen: 'High (for leaf growth)',
          phosphorus: 'Medium',
          potassium: 'Medium',
          recommendation: 'Apply urea as top dressing',
        );
      case GrowthStage.flowering:
        return NutrientNeeds(
          nitrogen: 'Medium',
          phosphorus: 'High',
          potassium: 'High',
          recommendation: 'Apply NPK (10:26:26) or MOP',
        );
      case GrowthStage.fruitDevelopment:
        return NutrientNeeds(
          nitrogen: 'Low',
          phosphorus: 'Medium',
          potassium: 'Very High (for quality)',
          recommendation: 'Apply potash for better fruit/grain quality',
        );
      case GrowthStage.maturation:
      case GrowthStage.harvest:
        return NutrientNeeds(
          nitrogen: 'None',
          phosphorus: 'None',
          potassium: 'None',
          recommendation: 'No fertilizer needed at this stage',
        );
    }
  }

  List<String> _getCurrentActivities(GrowthStage stage, CropData cropData) {
    switch (stage) {
      case GrowthStage.germination:
        return [
          'Monitor for seed germination',
          'Maintain soil moisture',
          'Watch for bird damage',
          'Gap filling if needed',
        ];
      case GrowthStage.vegetative:
        return [
          'Apply nitrogen fertilizer',
          'Weed control',
          'Thinning if required',
          'Pest monitoring',
        ];
      case GrowthStage.flowering:
        return [
          'Critical irrigation',
          'Apply potash and phosphorus',
          'Monitor for pests',
          'Avoid water stress',
        ];
      case GrowthStage.fruitDevelopment:
        return [
          'Regular irrigation',
          'Apply potash for quality',
          'Disease monitoring',
          'Support if needed',
        ];
      case GrowthStage.maturation:
        return [
          'Reduce irrigation',
          'Monitor for maturity signs',
          'Prepare for harvest',
          'Check market prices',
        ];
      case GrowthStage.harvest:
        return [
          'Harvest at right moisture',
          'Post-harvest processing',
          'Storage preparation',
          'Marketing',
        ];
    }
  }

  List<String> _getGrowthAlerts(
      GrowthStage stage, int daysSinceSowing, CropData cropData) {
    final alerts = <String>[];

    if (stage == GrowthStage.flowering) {
      alerts.add('🔴 Critical stage! Do not miss irrigation.');
    }

    if (cropData.totalDays - daysSinceSowing <= 14) {
      alerts.add(
          '🟡 Harvest approaching in ${cropData.totalDays - daysSinceSowing} days.');
    }

    return alerts;
  }

  CropRecommendation _getIrrigationRecommendation(
    GrowthStage stage,
    double soilMoisture,
    double temperature,
  ) {
    String title, description;
    RecommendationPriority priority;

    if (soilMoisture < 30) {
      priority = RecommendationPriority.urgent;
      title = 'Urgent Irrigation Needed';
      description =
          'Soil moisture is critically low. Irrigate immediately to prevent crop damage.';
    } else if (soilMoisture < 50) {
      priority = RecommendationPriority.high;
      title = 'Irrigation Recommended';
      description = 'Schedule irrigation within 24-48 hours.';
    } else if (soilMoisture > 80) {
      priority = RecommendationPriority.medium;
      title = 'Avoid Over-watering';
      description = 'Soil moisture is high. Skip next irrigation.';
    } else {
      priority = RecommendationPriority.low;
      title = 'Irrigation Status OK';
      description = 'Soil moisture is optimal. Continue regular schedule.';
    }

    if (temperature > 35 && priority != RecommendationPriority.urgent) {
      priority = RecommendationPriority.high;
      description += ' Consider evening irrigation due to high temperature.';
    }

    return CropRecommendation(
      type: RecommendationType.irrigation,
      title: title,
      titleLocal: title, // Would translate in production
      description: description,
      descriptionLocal: description,
      priority: priority,
      timing: priority == RecommendationPriority.urgent
          ? 'Now'
          : 'Within 24-48 hours',
      icon: '💧',
    );
  }

  CropRecommendation _getFertilizerRecommendation(
    String cropName,
    GrowthStage stage,
    String soilType,
    double? soilPH,
  ) {
    final nutrientNeeds = _getNutrientNeeds(
        stage, _cropDatabase[cropName.toLowerCase()] ?? _defaultCropData);

    return CropRecommendation(
      type: RecommendationType.fertilizer,
      title: 'Fertilizer Schedule',
      titleLocal: 'खत वेळापत्रक',
      description: nutrientNeeds.recommendation,
      descriptionLocal: nutrientNeeds.recommendation,
      priority: stage == GrowthStage.flowering
          ? RecommendationPriority.high
          : RecommendationPriority.medium,
      timing: 'This week',
      estimatedCost: 800,
      icon: '🌿',
    );
  }

  List<CropRecommendation> _getPestRecommendations(
    String cropName,
    GrowthStage stage,
    double humidity,
    double temperature,
  ) {
    final recommendations = <CropRecommendation>[];

    // Humidity-based fungal warning
    if (humidity > 75) {
      recommendations.add(CropRecommendation(
        type: RecommendationType.pestControl,
        title: 'Fungal Disease Risk',
        titleLocal: 'बुरशीजन्य रोगाचा धोका',
        description:
            'High humidity increases fungal disease risk. Apply preventive fungicide.',
        descriptionLocal:
            'उच्च आर्द्रतेमुळे बुरशीजन्य रोगाचा धोका वाढतो. प्रतिबंधक बुरशीनाशक फवारणी करा.',
        priority: humidity > 85
            ? RecommendationPriority.high
            : RecommendationPriority.medium,
        timing: 'Within 2-3 days',
        estimatedCost: 400,
        icon: '🦠',
      ));
    }

    return recommendations;
  }

  double _calculateHealthScore(List<CropRecommendation> recommendations) {
    double score = 100;
    for (final rec in recommendations) {
      switch (rec.priority) {
        case RecommendationPriority.urgent:
          score -= 25;
          break;
        case RecommendationPriority.high:
          score -= 15;
          break;
        case RecommendationPriority.medium:
          score -= 5;
          break;
        case RecommendationPriority.low:
          break;
      }
    }
    return score.clamp(0, 100);
  }

  String _getNextMajorActivity(GrowthStage stage, String cropName) {
    switch (stage) {
      case GrowthStage.germination:
        return 'First fertilizer application';
      case GrowthStage.vegetative:
        return 'Top dressing with urea';
      case GrowthStage.flowering:
        return 'Critical irrigation management';
      case GrowthStage.fruitDevelopment:
        return 'Quality enhancement (potash)';
      case GrowthStage.maturation:
        return 'Harvest preparation';
      case GrowthStage.harvest:
        return 'Post-harvest processing';
    }
  }

  List<String> _getPreventiveMeasures(String cropName, GrowthStage stage) {
    return [
      'Regular field scouting (weekly)',
      'Remove and destroy infected plants',
      'Maintain proper plant spacing',
      'Use disease-resistant varieties',
      'Practice crop rotation',
      'Apply neem-based preventive spray',
    ];
  }

  List<String> _getSoilTypeRecommendations(String soilType) {
    switch (soilType.toLowerCase()) {
      case 'clay':
      case 'black':
        return [
          'Add sand or organic matter to improve drainage',
          'Avoid working when too wet',
          'Use raised beds for waterlogging prevention',
          'Apply gypsum for structure improvement',
        ];
      case 'sandy':
        return [
          'Add organic matter to improve water retention',
          'Use mulching to reduce evaporation',
          'Apply fertilizers in split doses',
          'Irrigate more frequently in smaller amounts',
        ];
      case 'loamy':
        return [
          'Excellent soil - maintain with organic matter',
          'Practice crop rotation',
          'Use cover crops in off-season',
        ];
      case 'red':
        return [
          'Often deficient in nitrogen and phosphorus',
          'Add lime if acidic',
          'Apply organic matter regularly',
        ];
      default:
        return [
          'Get soil tested for specific recommendations',
          'Add organic matter for improvement',
        ];
    }
  }

  List<String> _getSuggestedCrops(String soilType, double? pH) {
    switch (soilType.toLowerCase()) {
      case 'clay':
      case 'black':
        return ['Cotton', 'Soybean', 'Sugarcane', 'Wheat', 'Chickpea'];
      case 'sandy':
        return ['Groundnut', 'Watermelon', 'Carrot', 'Pearl Millet', 'Sesame'];
      case 'loamy':
        return ['Rice', 'Wheat', 'Vegetables', 'Cotton', 'Sugarcane'];
      case 'red':
        return ['Groundnut', 'Tobacco', 'Potato', 'Millets', 'Pulses'];
      default:
        return ['Consult local agriculture officer'];
    }
  }

  // Crop database
  static final Map<String, CropData> _cropDatabase = {
    'wheat': CropData(
      name: 'Wheat',
      totalDays: 120,
      baseWaterMM: 40,
      stages: [
        StageInfo(GrowthStage.germination, 14),
        StageInfo(GrowthStage.vegetative, 35),
        StageInfo(GrowthStage.flowering, 21),
        StageInfo(GrowthStage.fruitDevelopment, 35),
        StageInfo(GrowthStage.maturation, 15),
      ],
    ),
    'rice': CropData(
      name: 'Rice',
      totalDays: 130,
      baseWaterMM: 50,
      stages: [
        StageInfo(GrowthStage.germination, 14),
        StageInfo(GrowthStage.vegetative, 40),
        StageInfo(GrowthStage.flowering, 25),
        StageInfo(GrowthStage.fruitDevelopment, 35),
        StageInfo(GrowthStage.maturation, 16),
      ],
    ),
    'cotton': CropData(
      name: 'Cotton',
      totalDays: 180,
      baseWaterMM: 35,
      stages: [
        StageInfo(GrowthStage.germination, 14),
        StageInfo(GrowthStage.vegetative, 50),
        StageInfo(GrowthStage.flowering, 45),
        StageInfo(GrowthStage.fruitDevelopment, 50),
        StageInfo(GrowthStage.maturation, 21),
      ],
    ),
    'tomato': CropData(
      name: 'Tomato',
      totalDays: 120,
      baseWaterMM: 30,
      stages: [
        StageInfo(GrowthStage.germination, 10),
        StageInfo(GrowthStage.vegetative, 35),
        StageInfo(GrowthStage.flowering, 25),
        StageInfo(GrowthStage.fruitDevelopment, 40),
        StageInfo(GrowthStage.maturation, 10),
      ],
    ),
    'onion': CropData(
      name: 'Onion',
      totalDays: 150,
      baseWaterMM: 25,
      stages: [
        StageInfo(GrowthStage.germination, 14),
        StageInfo(GrowthStage.vegetative, 60),
        StageInfo(GrowthStage.flowering, 0), // No flowering for bulb
        StageInfo(GrowthStage.fruitDevelopment, 50),
        StageInfo(GrowthStage.maturation, 26),
      ],
    ),
  };

  static final CropData _defaultCropData = CropData(
    name: 'Generic Crop',
    totalDays: 120,
    baseWaterMM: 35,
    stages: [
      StageInfo(GrowthStage.germination, 14),
      StageInfo(GrowthStage.vegetative, 35),
      StageInfo(GrowthStage.flowering, 25),
      StageInfo(GrowthStage.fruitDevelopment, 35),
      StageInfo(GrowthStage.maturation, 11),
    ],
  );

  // Pest and disease database
  static final Map<String, List<PestDiseaseInfo>> _pestDiseaseDatabase = {
    'tomato': [
      PestDiseaseInfo(
        name: 'Late Blight',
        nameLocal: 'उशिरा झुलसा',
        type: PestType.fungal,
        susceptibleStages: [
          GrowthStage.vegetative,
          GrowthStage.flowering,
          GrowthStage.fruitDevelopment
        ],
        favorableHumidityMin: 75,
        favorableHumidityMax: 100,
        favorableTempMin: 15,
        favorableTempMax: 25,
        symptoms: ['Water-soaked lesions', 'White fuzzy growth', 'Brown spots'],
        prevention: [
          'Avoid overhead irrigation',
          'Maintain spacing',
          'Remove infected plants'
        ],
        organicTreatment: 'Bordeaux mixture spray',
        chemicalTreatment: 'Mancozeb 2.5g/L or Metalaxyl 2g/L',
        potentialLoss: 50,
      ),
      PestDiseaseInfo(
        name: 'Tomato Fruit Borer',
        nameLocal: 'फळ भुंगेरा',
        type: PestType.insect,
        susceptibleStages: [
          GrowthStage.flowering,
          GrowthStage.fruitDevelopment
        ],
        favorableHumidityMin: 40,
        favorableHumidityMax: 70,
        favorableTempMin: 25,
        favorableTempMax: 35,
        symptoms: ['Holes in fruits', 'Caterpillar inside', 'Fruit rot'],
        prevention: ['Pheromone traps', 'Regular monitoring', 'Neem spray'],
        organicTreatment: 'Bt spray or Neem oil 5ml/L',
        chemicalTreatment: 'Spinosad 0.3ml/L or Emamectin benzoate',
        potentialLoss: 30,
      ),
    ],
    'cotton': [
      PestDiseaseInfo(
        name: 'Pink Bollworm',
        nameLocal: 'गुलाबी बोंडआळी',
        type: PestType.insect,
        susceptibleStages: [
          GrowthStage.flowering,
          GrowthStage.fruitDevelopment
        ],
        favorableHumidityMin: 50,
        favorableHumidityMax: 80,
        favorableTempMin: 25,
        favorableTempMax: 35,
        symptoms: ['Rosette flowers', 'Holes in bolls', 'Damaged lint'],
        prevention: [
          'Early planting',
          'Destroy crop residue',
          'Pheromone traps'
        ],
        organicTreatment: 'Pheromone traps + Bt spray',
        chemicalTreatment: 'Profenofos 2ml/L',
        potentialLoss: 40,
      ),
    ],
    'wheat': [
      PestDiseaseInfo(
        name: 'Rust (Yellow/Brown)',
        nameLocal: 'गंज',
        type: PestType.fungal,
        susceptibleStages: [GrowthStage.vegetative, GrowthStage.flowering],
        favorableHumidityMin: 80,
        favorableHumidityMax: 100,
        favorableTempMin: 10,
        favorableTempMax: 20,
        symptoms: ['Yellow/orange pustules', 'Leaf yellowing', 'Reduced grain'],
        prevention: [
          'Resistant varieties',
          'Early sowing',
          'Balanced nutrition'
        ],
        organicTreatment: 'Trichoderma spray',
        chemicalTreatment: 'Propiconazole 1ml/L',
        potentialLoss: 35,
      ),
    ],
    'rice': [
      PestDiseaseInfo(
        name: 'Blast',
        nameLocal: 'ब्लास्ट',
        type: PestType.fungal,
        susceptibleStages: [GrowthStage.vegetative, GrowthStage.flowering],
        favorableHumidityMin: 85,
        favorableHumidityMax: 100,
        favorableTempMin: 20,
        favorableTempMax: 28,
        symptoms: ['Diamond-shaped lesions', 'Neck rot', 'Grain discoloration'],
        prevention: [
          'Resistant varieties',
          'Avoid excess nitrogen',
          'Proper spacing'
        ],
        organicTreatment: 'Pseudomonas-based biocontrol',
        chemicalTreatment: 'Tricyclazole 0.6g/L',
        potentialLoss: 45,
      ),
    ],
  };
}

// Data classes

enum GrowthStage {
  germination,
  vegetative,
  flowering,
  fruitDevelopment,
  maturation,
  harvest,
}

enum RecommendationType {
  irrigation,
  fertilizer,
  pestControl,
  protection,
  harvesting,
  general,
}

enum RecommendationPriority { urgent, high, medium, low }

enum PestType { insect, fungal, bacterial, viral, nematode }

enum RiskLevel { low, medium, high, critical }

enum SoilIssueSeverity { low, medium, high }

class CropData {
  final String name;
  final int totalDays;
  final double baseWaterMM;
  final List<StageInfo> stages;

  CropData({
    required this.name,
    required this.totalDays,
    required this.baseWaterMM,
    required this.stages,
  });
}

class StageInfo {
  final GrowthStage stage;
  final int durationDays;

  StageInfo(this.stage, this.durationDays);
}

class CropGrowthInfo {
  final String cropName;
  final DateTime sowingDate;
  final int daysSinceSowing;
  final GrowthStage currentStage;
  final int daysInCurrentStage;
  final int daysToNextStage;
  final DateTime expectedHarvestDate;
  final int daysToHarvest;
  final double growthPercentage;
  final WaterRequirement waterRequirement;
  final NutrientNeeds nutrientNeeds;
  final List<String> currentActivities;
  final List<String> alerts;

  CropGrowthInfo({
    required this.cropName,
    required this.sowingDate,
    required this.daysSinceSowing,
    required this.currentStage,
    required this.daysInCurrentStage,
    required this.daysToNextStage,
    required this.expectedHarvestDate,
    required this.daysToHarvest,
    required this.growthPercentage,
    required this.waterRequirement,
    required this.nutrientNeeds,
    required this.currentActivities,
    required this.alerts,
  });

  String get stageDisplayName {
    switch (currentStage) {
      case GrowthStage.germination:
        return 'Germination';
      case GrowthStage.vegetative:
        return 'Vegetative Growth';
      case GrowthStage.flowering:
        return 'Flowering';
      case GrowthStage.fruitDevelopment:
        return 'Fruit/Grain Development';
      case GrowthStage.maturation:
        return 'Maturation';
      case GrowthStage.harvest:
        return 'Ready for Harvest';
    }
  }
}

class WaterRequirement {
  final double amountMM;
  final String frequency;
  final bool isCritical;

  WaterRequirement({
    required this.amountMM,
    required this.frequency,
    required this.isCritical,
  });
}

class NutrientNeeds {
  final String nitrogen;
  final String phosphorus;
  final String potassium;
  final String recommendation;

  NutrientNeeds({
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.recommendation,
  });
}

class CropRecommendation {
  final RecommendationType type;
  final String title;
  final String titleLocal;
  final String description;
  final String descriptionLocal;
  final RecommendationPriority priority;
  final String timing;
  final double? estimatedCost;
  final String icon;

  CropRecommendation({
    required this.type,
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
    required this.priority,
    required this.timing,
    this.estimatedCost,
    required this.icon,
  });
}

class CropRecommendations {
  final CropGrowthInfo growthInfo;
  final List<CropRecommendation> recommendations;
  final double overallHealthScore;
  final String nextMajorActivity;

  CropRecommendations({
    required this.growthInfo,
    required this.recommendations,
    required this.overallHealthScore,
    required this.nextMajorActivity,
  });
}

class PestDiseaseInfo {
  final String name;
  final String nameLocal;
  final PestType type;
  final List<GrowthStage> susceptibleStages;
  final double favorableHumidityMin;
  final double favorableHumidityMax;
  final double favorableTempMin;
  final double favorableTempMax;
  final List<String> symptoms;
  final List<String> prevention;
  final String organicTreatment;
  final String chemicalTreatment;
  final int potentialLoss;

  PestDiseaseInfo({
    required this.name,
    required this.nameLocal,
    required this.type,
    required this.susceptibleStages,
    required this.favorableHumidityMin,
    required this.favorableHumidityMax,
    required this.favorableTempMin,
    required this.favorableTempMax,
    required this.symptoms,
    required this.prevention,
    required this.organicTreatment,
    required this.chemicalTreatment,
    required this.potentialLoss,
  });
}

class PestRisk {
  final String name;
  final String nameLocal;
  final PestType type;
  final RiskLevel riskLevel;
  final double riskScore;
  final List<String> symptoms;
  final List<String> prevention;
  final String organicTreatment;
  final String chemicalTreatment;
  final int estimatedLossIfUntreated;

  PestRisk({
    required this.name,
    required this.nameLocal,
    required this.type,
    required this.riskLevel,
    required this.riskScore,
    required this.symptoms,
    required this.prevention,
    required this.organicTreatment,
    required this.chemicalTreatment,
    required this.estimatedLossIfUntreated,
  });
}

class PestDiseaseRisk {
  final String cropName;
  final RiskLevel overallRisk;
  final List<PestRisk> risks;
  final List<String> preventiveMeasures;

  PestDiseaseRisk({
    required this.cropName,
    required this.overallRisk,
    required this.risks,
    required this.preventiveMeasures,
  });
}

class SoilIssue {
  final String type;
  final SoilIssueSeverity severity;
  final String description;
  final String solution;

  SoilIssue({
    required this.type,
    required this.severity,
    required this.description,
    required this.solution,
  });
}

class NPKLevels {
  final double? nitrogen;
  final double? phosphorus;
  final double? potassium;

  NPKLevels({this.nitrogen, this.phosphorus, this.potassium});
}

class SoilHealthReport {
  final String soilType;
  final double healthScore;
  final double? pH;
  final NPKLevels npk;
  final double? organicCarbon;
  final double? moisture;
  final List<SoilIssue> issues;
  final List<String> recommendations;
  final List<String> suggestedCrops;

  SoilHealthReport({
    required this.soilType,
    required this.healthScore,
    this.pH,
    required this.npk,
    this.organicCarbon,
    this.moisture,
    required this.issues,
    required this.recommendations,
    required this.suggestedCrops,
  });
}
