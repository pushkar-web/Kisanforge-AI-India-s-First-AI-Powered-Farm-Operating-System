/// KisanForge AI - Farm Analytics Service
/// Comprehensive analytics for farm performance and insights

import 'dart:math' as math;

class FarmAnalyticsService {
  static final FarmAnalyticsService _instance = FarmAnalyticsService._internal();
  factory FarmAnalyticsService() => _instance;
  FarmAnalyticsService._internal();

  /// Get comprehensive farm health score
  FarmHealthScore calculateFarmHealthScore({
    required double soilHealth,
    required double cropHealth,
    required double waterEfficiency,
    required double yieldPerformance,
    required double financialHealth,
  }) {
    // Weighted average for overall score
    final overallScore = (
      soilHealth * 0.20 +
      cropHealth * 0.25 +
      waterEfficiency * 0.20 +
      yieldPerformance * 0.20 +
      financialHealth * 0.15
    );

    final grade = _getGrade(overallScore);
    final recommendations = _generateHealthRecommendations(
      soilHealth: soilHealth,
      cropHealth: cropHealth,
      waterEfficiency: waterEfficiency,
      yieldPerformance: yieldPerformance,
      financialHealth: financialHealth,
    );

    return FarmHealthScore(
      overallScore: overallScore,
      grade: grade,
      soilHealth: soilHealth,
      cropHealth: cropHealth,
      waterEfficiency: waterEfficiency,
      yieldPerformance: yieldPerformance,
      financialHealth: financialHealth,
      recommendations: recommendations,
    );
  }

  /// Get yield analytics
  YieldAnalytics getYieldAnalytics({
    required String crop,
    required double areaHectares,
    required List<SeasonYield> historicalYields,
  }) {
    if (historicalYields.isEmpty) {
      return YieldAnalytics(
        averageYield: 0,
        bestYield: 0,
        worstYield: 0,
        trend: YieldTrend.stable,
        percentileRank: 50,
        comparedToDistrictAverage: 0,
        potentialYield: _getExpectedYield(crop),
        yieldGap: 0,
        recommendations: [],
      );
    }

    // Calculate statistics
    final yields = historicalYields.map((y) => y.yieldPerHectare).toList();
    final averageYield = yields.reduce((a, b) => a + b) / yields.length;
    final bestYield = yields.reduce(math.max);
    final worstYield = yields.reduce(math.min);

    // Trend analysis
    YieldTrend trend = YieldTrend.stable;
    if (historicalYields.length >= 2) {
      final recentYields = historicalYields.take(3).map((y) => y.yieldPerHectare).toList();
      final olderYields = historicalYields.skip(3).map((y) => y.yieldPerHectare).toList();
      
      if (olderYields.isNotEmpty) {
        final recentAvg = recentYields.reduce((a, b) => a + b) / recentYields.length;
        final olderAvg = olderYields.reduce((a, b) => a + b) / olderYields.length;
        
        if (recentAvg > olderAvg * 1.1) {
          trend = YieldTrend.improving;
        } else if (recentAvg < olderAvg * 0.9) {
          trend = YieldTrend.declining;
        }
      }
    }

    // Expected yield for crop
    final potentialYield = _getExpectedYield(crop);
    final yieldGap = potentialYield - averageYield;
    final comparedToDistrictAverage = (averageYield / potentialYield * 100) - 100;

    // Generate recommendations
    final recommendations = <YieldRecommendation>[];
    if (yieldGap > potentialYield * 0.2) {
      recommendations.add(YieldRecommendation(
        category: 'Soil Management',
        action: 'Consider soil testing and nutrient management',
        actionLocal: 'मृदा चाचणी आणि पोषक व्यवस्थापन करा',
        potentialImprovement: 15,
      ));
    }
    if (trend == YieldTrend.declining) {
      recommendations.add(YieldRecommendation(
        category: 'Variety Selection',
        action: 'Consider high-yielding disease-resistant varieties',
        actionLocal: 'उच्च उत्पादक रोग-प्रतिरोधक वाणांचा विचार करा',
        potentialImprovement: 20,
      ));
    }

    return YieldAnalytics(
      averageYield: averageYield,
      bestYield: bestYield,
      worstYield: worstYield,
      trend: trend,
      percentileRank: ((averageYield / potentialYield) * 100).clamp(0, 100),
      comparedToDistrictAverage: comparedToDistrictAverage,
      potentialYield: potentialYield,
      yieldGap: yieldGap,
      recommendations: recommendations,
      historicalYields: historicalYields,
    );
  }

  /// Get financial analytics
  FinancialAnalytics getFinancialAnalytics({
    required List<CropExpense> expenses,
    required List<CropRevenue> revenues,
    required double totalAreaHectares,
  }) {
    final totalExpenses = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final totalRevenue = revenues.fold<double>(0, (sum, r) => sum + r.amount);
    final netProfit = totalRevenue - totalExpenses;
    final profitMargin = totalRevenue > 0 ? (netProfit / totalRevenue * 100) : 0;
    final roi = totalExpenses > 0 ? (netProfit / totalExpenses * 100) : 0;

    // Cost breakdown by category
    final costBreakdown = <String, double>{};
    for (var expense in expenses) {
      costBreakdown[expense.category] = (costBreakdown[expense.category] ?? 0) + expense.amount;
    }

    // Per hectare metrics
    final expensePerHectare = totalExpenses / totalAreaHectares;
    final revenuePerHectare = totalRevenue / totalAreaHectares;
    final profitPerHectare = netProfit / totalAreaHectares;

    // Generate insights
    final insights = <FinancialInsight>[];
    
    // Check for high expense categories
    for (var entry in costBreakdown.entries) {
      final percentage = entry.value / totalExpenses * 100;
      if (percentage > 30) {
        insights.add(FinancialInsight(
          type: InsightType.warning,
          title: 'High ${entry.key} Cost',
          titleLocal: 'उच्च ${entry.key} खर्च',
          description: '${entry.key} accounts for ${percentage.toStringAsFixed(1)}% of total expenses',
          descriptionLocal: '${entry.key} एकूण खर्चाच्या ${percentage.toStringAsFixed(1)}% आहे',
          actionable: true,
        ));
      }
    }

    if (profitMargin < 20) {
      insights.add(FinancialInsight(
        type: InsightType.critical,
        title: 'Low Profit Margin',
        titleLocal: 'कमी नफा मार्जिन',
        description: 'Profit margin is only ${profitMargin.toStringAsFixed(1)}%. Consider reducing costs or improving yields.',
        descriptionLocal: 'नफा मार्जिन फक्त ${profitMargin.toStringAsFixed(1)}% आहे. खर्च कमी करा किंवा उत्पादन वाढवा.',
        actionable: true,
      ));
    }

    return FinancialAnalytics(
      totalExpenses: totalExpenses,
      totalRevenue: totalRevenue,
      netProfit: netProfit,
      profitMargin: profitMargin.toDouble(),
      roi: roi.toDouble(),
      expensePerHectare: expensePerHectare,
      revenuePerHectare: revenuePerHectare,
      profitPerHectare: profitPerHectare,
      costBreakdown: costBreakdown,
      insights: insights,
    );
  }

  /// Get water usage analytics
  WaterAnalytics getWaterAnalytics({
    required String crop,
    required double areaHectares,
    required double totalWaterUsedLiters,
    required int irrigationCount,
    required String irrigationMethod,
  }) {
    // Expected water requirement per hectare
    final expectedWaterPerHectare = _getExpectedWaterRequirement(crop);
    final actualWaterPerHectare = totalWaterUsedLiters / areaHectares;
    
    // Water efficiency
    final efficiency = math.min(1.0, expectedWaterPerHectare / actualWaterPerHectare);
    final efficiencyPercentage = efficiency * 100;
    
    // Water savings potential
    final potentialSavings = (actualWaterPerHectare - expectedWaterPerHectare) * areaHectares;
    
    // Irrigation method efficiency
    final methodEfficiency = _getIrrigationMethodEfficiency(irrigationMethod);

    // Recommendations
    final recommendations = <WaterRecommendation>[];
    
    if (efficiencyPercentage < 70) {
      recommendations.add(WaterRecommendation(
        priority: Priority.high,
        action: 'Consider upgrading to drip irrigation',
        actionLocal: 'ठिबक सिंचन पद्धतीचा विचार करा',
        savingsPercentage: 40,
        implementationCost: 45000,
      ));
    }
    
    if (irrigationMethod == 'flood' || irrigationMethod == 'surface') {
      recommendations.add(WaterRecommendation(
        priority: Priority.medium,
        action: 'Switch to micro-irrigation for water savings',
        actionLocal: 'पाण्याच्या बचतीसाठी सूक्ष्म सिंचनाकडे जा',
        savingsPercentage: 50,
        implementationCost: 60000,
      ));
    }

    return WaterAnalytics(
      totalWaterUsed: totalWaterUsedLiters,
      waterPerHectare: actualWaterPerHectare,
      expectedWaterPerHectare: expectedWaterPerHectare,
      efficiencyPercentage: efficiencyPercentage,
      irrigationCount: irrigationCount,
      irrigationMethodEfficiency: methodEfficiency,
      potentialSavingsLiters: potentialSavings > 0 ? potentialSavings : 0,
      recommendations: recommendations,
    );
  }

  /// Get seasonal planner
  SeasonalPlan getSeasonalPlan({
    required String crop,
    required DateTime sowingDate,
    required String region,
  }) {
    final cropInfo = _getCropCalendarInfo(crop);
    final activities = <PlannedActivity>[];
    
    var currentDate = sowingDate;
    
    for (var activity in cropInfo['activities'] as List<Map<String, dynamic>>) {
      final activityDate = currentDate.add(Duration(days: activity['daysAfterSowing'] as int));
      activities.add(PlannedActivity(
        name: activity['name'] as String,
        nameLocal: activity['nameLocal'] as String,
        scheduledDate: activityDate,
        daysAfterSowing: activity['daysAfterSowing'] as int,
        description: activity['description'] as String,
        descriptionLocal: activity['descriptionLocal'] as String,
        isCompleted: DateTime.now().isAfter(activityDate),
        resources: List<String>.from(activity['resources'] as List),
      ));
    }

    final expectedHarvestDate = sowingDate.add(Duration(days: cropInfo['daysToHarvest'] as int));
    
    return SeasonalPlan(
      crop: crop,
      sowingDate: sowingDate,
      expectedHarvestDate: expectedHarvestDate,
      growthPeriodDays: cropInfo['daysToHarvest'] as int,
      activities: activities,
      currentStage: _getCurrentGrowthStage(sowingDate, cropInfo),
      upcomingActivity: activities.firstWhere(
        (a) => !a.isCompleted,
        orElse: () => activities.last,
      ),
    );
  }

  /// Get comparison with neighbors
  BenchmarkAnalysis benchmarkWithNeighbors({
    required String crop,
    required double yourYield,
    required double yourExpensePerHectare,
  }) {
    // Simulated district data
    final districtAverageYield = _getExpectedYield(crop) * 0.85;
    final topFarmerYield = _getExpectedYield(crop) * 1.1;
    final districtAverageExpense = _getExpectedExpense(crop);
    
    final yieldPercentile = (yourYield / topFarmerYield * 100).clamp(0.0, 100.0);
    final expenseEfficiency = (districtAverageExpense / yourExpensePerHectare * 100).clamp(0.0, 200.0);
    
    return BenchmarkAnalysis(
      yourYield: yourYield,
      districtAverageYield: districtAverageYield,
      topFarmerYield: topFarmerYield,
      yourExpensePerHectare: yourExpensePerHectare,
      districtAverageExpense: districtAverageExpense,
      yieldPercentile: yieldPercentile.toDouble(),
      expenseEfficiency: expenseEfficiency.toDouble(),
      ranking: yieldPercentile > 80 ? 'Top 20%' : yieldPercentile > 50 ? 'Top 50%' : 'Below Average',
      improvementAreas: _getImprovementAreas(yourYield, districtAverageYield, yourExpensePerHectare, districtAverageExpense),
    );
  }

  // Private helper methods
  String _getGrade(double score) {
    if (score >= 90) return 'A+';
    if (score >= 80) return 'A';
    if (score >= 70) return 'B+';
    if (score >= 60) return 'B';
    if (score >= 50) return 'C';
    return 'D';
  }

  List<HealthRecommendation> _generateHealthRecommendations({
    required double soilHealth,
    required double cropHealth,
    required double waterEfficiency,
    required double yieldPerformance,
    required double financialHealth,
  }) {
    final recommendations = <HealthRecommendation>[];

    if (soilHealth < 70) {
      recommendations.add(HealthRecommendation(
        area: 'Soil Health',
        priority: Priority.high,
        action: 'Conduct soil testing and add recommended nutrients',
        actionLocal: 'मृदा चाचणी करा आणि शिफारस केलेले पोषक घटक घाला',
        expectedImprovement: 15,
      ));
    }

    if (cropHealth < 70) {
      recommendations.add(HealthRecommendation(
        area: 'Crop Health',
        priority: Priority.critical,
        action: 'Monitor for pests and diseases, consider integrated pest management',
        actionLocal: 'कीड आणि रोगांवर लक्ष ठेवा, एकात्मिक कीड व्यवस्थापनाचा विचार करा',
        expectedImprovement: 20,
      ));
    }

    if (waterEfficiency < 60) {
      recommendations.add(HealthRecommendation(
        area: 'Water Efficiency',
        priority: Priority.medium,
        action: 'Upgrade irrigation system to drip or sprinkler',
        actionLocal: 'सिंचन प्रणाली ठिबक किंवा स्प्रिंकलरमध्ये अपग्रेड करा',
        expectedImprovement: 30,
      ));
    }

    return recommendations;
  }

  double _getExpectedYield(String crop) {
    final yields = {
      'soybean': 25.0, // quintal per hectare
      'cotton': 20.0,
      'wheat': 45.0,
      'rice': 55.0,
      'maize': 75.0,
      'sugarcane': 800.0,
    };
    return yields[crop.toLowerCase()] ?? 30.0;
  }

  double _getExpectedWaterRequirement(String crop) {
    // Liters per hectare per season
    final requirements = {
      'soybean': 4500000.0,
      'cotton': 7000000.0,
      'wheat': 4000000.0,
      'rice': 12000000.0,
      'maize': 5000000.0,
      'sugarcane': 20000000.0,
    };
    return requirements[crop.toLowerCase()] ?? 5000000.0;
  }

  double _getIrrigationMethodEfficiency(String method) {
    final efficiencies = {
      'drip': 90.0,
      'sprinkler': 75.0,
      'surface': 50.0,
      'flood': 40.0,
    };
    return efficiencies[method.toLowerCase()] ?? 50.0;
  }

  double _getExpectedExpense(String crop) {
    final expenses = {
      'soybean': 35000.0, // per hectare
      'cotton': 50000.0,
      'wheat': 30000.0,
      'rice': 45000.0,
      'maize': 25000.0,
      'sugarcane': 80000.0,
    };
    return expenses[crop.toLowerCase()] ?? 40000.0;
  }

  Map<String, dynamic> _getCropCalendarInfo(String crop) {
    // Simplified crop calendar
    return {
      'daysToHarvest': 120,
      'activities': [
        {
          'name': 'Seed Treatment',
          'nameLocal': 'बियाणे प्रक्रिया',
          'daysAfterSowing': 0,
          'description': 'Treat seeds with fungicide before sowing',
          'descriptionLocal': 'पेरणीपूर्वी बियाण्यांवर बुरशीनाशकाने प्रक्रिया करा',
          'resources': ['Fungicide', 'Seeds'],
        },
        {
          'name': 'First Irrigation',
          'nameLocal': 'पहिली सिंचाई',
          'daysAfterSowing': 3,
          'description': 'Light irrigation for germination',
          'descriptionLocal': 'उगवणीसाठी हलके सिंचन',
          'resources': ['Water'],
        },
        {
          'name': 'Weeding',
          'nameLocal': 'तण काढणी',
          'daysAfterSowing': 20,
          'description': 'Remove weeds to reduce competition',
          'descriptionLocal': 'स्पर्धा कमी करण्यासाठी तण काढा',
          'resources': ['Labor', 'Weeder'],
        },
        {
          'name': 'First Fertilizer',
          'nameLocal': 'पहिले खत',
          'daysAfterSowing': 25,
          'description': 'Apply nitrogen fertilizer',
          'descriptionLocal': 'नायट्रोजन खत द्या',
          'resources': ['Urea', 'Labor'],
        },
        {
          'name': 'Pest Monitoring',
          'nameLocal': 'कीड निरीक्षण',
          'daysAfterSowing': 35,
          'description': 'Check for pest infestation',
          'descriptionLocal': 'कीड प्रादुर्भाव तपासा',
          'resources': ['Pheromone traps'],
        },
        {
          'name': 'Second Irrigation',
          'nameLocal': 'दुसरी सिंचाई',
          'daysAfterSowing': 45,
          'description': 'Critical irrigation during flowering',
          'descriptionLocal': 'फुलोऱ्यादरम्यान महत्वाचे सिंचन',
          'resources': ['Water'],
        },
        {
          'name': 'Harvest',
          'nameLocal': 'कापणी',
          'daysAfterSowing': 120,
          'description': 'Harvest at optimal maturity',
          'descriptionLocal': 'योग्य परिपक्वतेवर कापणी करा',
          'resources': ['Harvester', 'Labor', 'Storage bags'],
        },
      ],
    };
  }

  String _getCurrentGrowthStage(DateTime sowingDate, Map<String, dynamic> cropInfo) {
    final daysSinceSowing = DateTime.now().difference(sowingDate).inDays;
    final totalDays = cropInfo['daysToHarvest'] as int;
    
    if (daysSinceSowing < 0) return 'Not Yet Sown';
    if (daysSinceSowing < totalDays * 0.1) return 'Germination';
    if (daysSinceSowing < totalDays * 0.25) return 'Seedling';
    if (daysSinceSowing < totalDays * 0.5) return 'Vegetative';
    if (daysSinceSowing < totalDays * 0.7) return 'Flowering';
    if (daysSinceSowing < totalDays * 0.9) return 'Grain Filling';
    if (daysSinceSowing < totalDays) return 'Maturity';
    return 'Ready for Harvest';
  }

  List<String> _getImprovementAreas(double yourYield, double districtYield, double yourExpense, double districtExpense) {
    final areas = <String>[];
    
    if (yourYield < districtYield * 0.9) {
      areas.add('Yield improvement needed');
    }
    if (yourExpense > districtExpense * 1.2) {
      areas.add('Cost reduction opportunity');
    }
    
    return areas;
  }
}

// Data classes
enum Priority { low, medium, high, critical }
enum YieldTrend { improving, stable, declining }
enum InsightType { info, warning, critical, success }

class FarmHealthScore {
  final double overallScore;
  final String grade;
  final double soilHealth;
  final double cropHealth;
  final double waterEfficiency;
  final double yieldPerformance;
  final double financialHealth;
  final List<HealthRecommendation> recommendations;

  FarmHealthScore({
    required this.overallScore,
    required this.grade,
    required this.soilHealth,
    required this.cropHealth,
    required this.waterEfficiency,
    required this.yieldPerformance,
    required this.financialHealth,
    required this.recommendations,
  });
}

class HealthRecommendation {
  final String area;
  final Priority priority;
  final String action;
  final String actionLocal;
  final double expectedImprovement;

  HealthRecommendation({
    required this.area,
    required this.priority,
    required this.action,
    required this.actionLocal,
    required this.expectedImprovement,
  });
}

class SeasonYield {
  final String season;
  final int year;
  final double yieldPerHectare;
  final String crop;

  SeasonYield({
    required this.season,
    required this.year,
    required this.yieldPerHectare,
    required this.crop,
  });
}

class YieldAnalytics {
  final double averageYield;
  final double bestYield;
  final double worstYield;
  final YieldTrend trend;
  final double percentileRank;
  final double comparedToDistrictAverage;
  final double potentialYield;
  final double yieldGap;
  final List<YieldRecommendation> recommendations;
  final List<SeasonYield>? historicalYields;

  YieldAnalytics({
    required this.averageYield,
    required this.bestYield,
    required this.worstYield,
    required this.trend,
    required this.percentileRank,
    required this.comparedToDistrictAverage,
    required this.potentialYield,
    required this.yieldGap,
    required this.recommendations,
    this.historicalYields,
  });
}

class YieldRecommendation {
  final String category;
  final String action;
  final String actionLocal;
  final double potentialImprovement;

  YieldRecommendation({
    required this.category,
    required this.action,
    required this.actionLocal,
    required this.potentialImprovement,
  });
}

class CropExpense {
  final String category;
  final double amount;
  final DateTime date;
  final String description;

  CropExpense({
    required this.category,
    required this.amount,
    required this.date,
    required this.description,
  });
}

class CropRevenue {
  final double amount;
  final DateTime date;
  final String source;
  final double quantity;

  CropRevenue({
    required this.amount,
    required this.date,
    required this.source,
    required this.quantity,
  });
}

class FinancialAnalytics {
  final double totalExpenses;
  final double totalRevenue;
  final double netProfit;
  final double profitMargin;
  final double roi;
  final double expensePerHectare;
  final double revenuePerHectare;
  final double profitPerHectare;
  final Map<String, double> costBreakdown;
  final List<FinancialInsight> insights;

  FinancialAnalytics({
    required this.totalExpenses,
    required this.totalRevenue,
    required this.netProfit,
    required this.profitMargin,
    required this.roi,
    required this.expensePerHectare,
    required this.revenuePerHectare,
    required this.profitPerHectare,
    required this.costBreakdown,
    required this.insights,
  });
}

class FinancialInsight {
  final InsightType type;
  final String title;
  final String titleLocal;
  final String description;
  final String descriptionLocal;
  final bool actionable;

  FinancialInsight({
    required this.type,
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
    required this.actionable,
  });
}

class WaterAnalytics {
  final double totalWaterUsed;
  final double waterPerHectare;
  final double expectedWaterPerHectare;
  final double efficiencyPercentage;
  final int irrigationCount;
  final double irrigationMethodEfficiency;
  final double potentialSavingsLiters;
  final List<WaterRecommendation> recommendations;

  WaterAnalytics({
    required this.totalWaterUsed,
    required this.waterPerHectare,
    required this.expectedWaterPerHectare,
    required this.efficiencyPercentage,
    required this.irrigationCount,
    required this.irrigationMethodEfficiency,
    required this.potentialSavingsLiters,
    required this.recommendations,
  });
}

class WaterRecommendation {
  final Priority priority;
  final String action;
  final String actionLocal;
  final double savingsPercentage;
  final double implementationCost;

  WaterRecommendation({
    required this.priority,
    required this.action,
    required this.actionLocal,
    required this.savingsPercentage,
    required this.implementationCost,
  });
}

class SeasonalPlan {
  final String crop;
  final DateTime sowingDate;
  final DateTime expectedHarvestDate;
  final int growthPeriodDays;
  final List<PlannedActivity> activities;
  final String currentStage;
  final PlannedActivity upcomingActivity;

  SeasonalPlan({
    required this.crop,
    required this.sowingDate,
    required this.expectedHarvestDate,
    required this.growthPeriodDays,
    required this.activities,
    required this.currentStage,
    required this.upcomingActivity,
  });
}

class PlannedActivity {
  final String name;
  final String nameLocal;
  final DateTime scheduledDate;
  final int daysAfterSowing;
  final String description;
  final String descriptionLocal;
  final bool isCompleted;
  final List<String> resources;

  PlannedActivity({
    required this.name,
    required this.nameLocal,
    required this.scheduledDate,
    required this.daysAfterSowing,
    required this.description,
    required this.descriptionLocal,
    required this.isCompleted,
    required this.resources,
  });
}

class BenchmarkAnalysis {
  final double yourYield;
  final double districtAverageYield;
  final double topFarmerYield;
  final double yourExpensePerHectare;
  final double districtAverageExpense;
  final double yieldPercentile;
  final double expenseEfficiency;
  final String ranking;
  final List<String> improvementAreas;

  BenchmarkAnalysis({
    required this.yourYield,
    required this.districtAverageYield,
    required this.topFarmerYield,
    required this.yourExpensePerHectare,
    required this.districtAverageExpense,
    required this.yieldPercentile,
    required this.expenseEfficiency,
    required this.ranking,
    required this.improvementAreas,
  });
}
