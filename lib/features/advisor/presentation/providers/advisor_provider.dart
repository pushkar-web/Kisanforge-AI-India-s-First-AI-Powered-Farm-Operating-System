/// KisanForge AI - Advisor Provider
/// State management for daily farming advice

import 'package:flutter_riverpod/flutter_riverpod.dart';

// Weather Alert Model
class WeatherAlert {
  final String title;
  final String message;
  final String? messageLocal;
  final String severity; // 'high', 'medium', 'low'
  final DateTime validUntil;

  WeatherAlert({
    required this.title,
    required this.message,
    this.messageLocal,
    required this.severity,
    required this.validUntil,
  });
}

// Farm Task Model
class FarmTask {
  final String id;
  final String title;
  final String titleLocal;
  final String type; // 'irrigation', 'fertilizer', 'spray', 'harvest', 'other'
  final String priority; // 'high', 'medium', 'low'
  final String? scheduledTime;
  final bool isCompleted;
  final String? cropId;

  FarmTask({
    required this.id,
    required this.title,
    required this.titleLocal,
    required this.type,
    required this.priority,
    this.scheduledTime,
    this.isCompleted = false,
    this.cropId,
  });

  FarmTask copyWith({bool? isCompleted}) {
    return FarmTask(
      id: id,
      title: title,
      titleLocal: titleLocal,
      type: type,
      priority: priority,
      scheduledTime: scheduledTime,
      isCompleted: isCompleted ?? this.isCompleted,
      cropId: cropId,
    );
  }
}

// Day Forecast Model
class DayForecast {
  final String dayName;
  final String condition; // 'sunny', 'cloudy', 'rainy', 'partly_cloudy'
  final int high;
  final int low;
  final int rainChance;
  final int humidity;

  DayForecast({
    required this.dayName,
    required this.condition,
    required this.high,
    required this.low,
    required this.rainChance,
    required this.humidity,
  });
}

// Crop Advice Model
class CropAdvice {
  final String cropId;
  final String cropName;
  final String currentStage;
  final int daysAfterSowing;
  final String advice;
  final String adviceLocal;

  CropAdvice({
    required this.cropId,
    required this.cropName,
    required this.currentStage,
    required this.daysAfterSowing,
    required this.advice,
    required this.adviceLocal,
  });
}

// Irrigation Advice Model
class IrrigationAdvice {
  final String nextIrrigationTime;
  final double waterRequired; // in mm
  final double soilMoisturePercent;
  final String? recommendation;

  IrrigationAdvice({
    required this.nextIrrigationTime,
    required this.waterRequired,
    required this.soilMoisturePercent,
    this.recommendation,
  });
}

// Pest Alert Model
class PestAlert {
  final String id;
  final String pestName;
  final String affectedCrop;
  final String severity; // 'high', 'medium', 'low'
  final String prevention;
  final String? treatment;

  PestAlert({
    required this.id,
    required this.pestName,
    required this.affectedCrop,
    required this.severity,
    required this.prevention,
    this.treatment,
  });
}

// Market Tip Model
class MarketTip {
  final String cropName;
  final String message;
  final String trend; // 'up', 'down'
  final String priceChange;

  MarketTip({
    required this.cropName,
    required this.message,
    required this.trend,
    required this.priceChange,
  });
}

// Advisor State
class AdvisorState {
  final bool isLoading;
  final String? error;
  final WeatherAlert? weatherAlert;
  final int currentTemp;
  final String dailyTip;
  final List<FarmTask> todayTasks;
  final List<DayForecast> weatherForecast;
  final List<CropAdvice> cropAdvice;
  final IrrigationAdvice? irrigationAdvice;
  final List<PestAlert> pestAlerts;
  final List<MarketTip> marketTips;

  const AdvisorState({
    this.isLoading = false,
    this.error,
    this.weatherAlert,
    this.currentTemp = 28,
    this.dailyTip = '',
    this.todayTasks = const [],
    this.weatherForecast = const [],
    this.cropAdvice = const [],
    this.irrigationAdvice,
    this.pestAlerts = const [],
    this.marketTips = const [],
  });

  AdvisorState copyWith({
    bool? isLoading,
    String? error,
    WeatherAlert? weatherAlert,
    int? currentTemp,
    String? dailyTip,
    List<FarmTask>? todayTasks,
    List<DayForecast>? weatherForecast,
    List<CropAdvice>? cropAdvice,
    IrrigationAdvice? irrigationAdvice,
    List<PestAlert>? pestAlerts,
    List<MarketTip>? marketTips,
  }) {
    return AdvisorState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      weatherAlert: weatherAlert ?? this.weatherAlert,
      currentTemp: currentTemp ?? this.currentTemp,
      dailyTip: dailyTip ?? this.dailyTip,
      todayTasks: todayTasks ?? this.todayTasks,
      weatherForecast: weatherForecast ?? this.weatherForecast,
      cropAdvice: cropAdvice ?? this.cropAdvice,
      irrigationAdvice: irrigationAdvice ?? this.irrigationAdvice,
      pestAlerts: pestAlerts ?? this.pestAlerts,
      marketTips: marketTips ?? this.marketTips,
    );
  }
}

class AdvisorNotifier extends StateNotifier<AdvisorState> {
  AdvisorNotifier() : super(const AdvisorState());

  Future<void> loadAdvisory() async {
    state = state.copyWith(isLoading: true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      state = state.copyWith(
        isLoading: false,
        currentTemp: 32,
        dailyTip:
            'Today is ideal for soybean spraying. Low wind speed (5 km/h) and no rain expected for next 48 hours.',
        weatherAlert: WeatherAlert(
          title: 'Heat Wave Warning',
          message:
              'Temperature expected to reach 40°C tomorrow. Increase irrigation frequency.',
          messageLocal:
              'उद्या तापमान ४०°C पर्यंत जाण्याची शक्यता. सिंचन वाढवा.',
          severity: 'medium',
          validUntil: DateTime.now().add(const Duration(days: 2)),
        ),
        todayTasks: _getMockTasks(),
        weatherForecast: _getMockForecast(),
        cropAdvice: _getMockCropAdvice(),
        irrigationAdvice: _getMockIrrigationAdvice(),
        pestAlerts: _getMockPestAlerts(),
        marketTips: _getMockMarketTips(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void toggleTask(String taskId) {
    final updatedTasks =
        state.todayTasks.map((task) {
          if (task.id == taskId) {
            return task.copyWith(isCompleted: !task.isCompleted);
          }
          return task;
        }).toList();

    state = state.copyWith(todayTasks: updatedTasks);
  }

  List<FarmTask> _getMockTasks() {
    return [
      FarmTask(
        id: '1',
        title: 'Irrigate Soybean Field',
        titleLocal: 'सोयाबीन शेताला पाणी द्या',
        type: 'irrigation',
        priority: 'high',
        scheduledTime: '6:00 AM - 8:00 AM',
      ),
      FarmTask(
        id: '2',
        title: 'Apply DAP fertilizer to Cotton',
        titleLocal: 'कापसाला DAP खत द्या',
        type: 'fertilizer',
        priority: 'medium',
        scheduledTime: '5:00 PM - 6:00 PM',
      ),
      FarmTask(
        id: '3',
        title: 'Check for pest in Onion',
        titleLocal: 'कांद्यात कीड तपासा',
        type: 'other',
        priority: 'low',
      ),
    ];
  }

  List<DayForecast> _getMockForecast() {
    return [
      DayForecast(
        dayName: 'Today',
        condition: 'sunny',
        high: 35,
        low: 24,
        rainChance: 0,
        humidity: 45,
      ),
      DayForecast(
        dayName: 'Tue',
        condition: 'sunny',
        high: 38,
        low: 26,
        rainChance: 0,
        humidity: 40,
      ),
      DayForecast(
        dayName: 'Wed',
        condition: 'partly_cloudy',
        high: 36,
        low: 25,
        rainChance: 20,
        humidity: 55,
      ),
      DayForecast(
        dayName: 'Thu',
        condition: 'cloudy',
        high: 33,
        low: 24,
        rainChance: 40,
        humidity: 65,
      ),
      DayForecast(
        dayName: 'Fri',
        condition: 'rainy',
        high: 30,
        low: 23,
        rainChance: 80,
        humidity: 80,
      ),
      DayForecast(
        dayName: 'Sat',
        condition: 'rainy',
        high: 29,
        low: 22,
        rainChance: 60,
        humidity: 75,
      ),
      DayForecast(
        dayName: 'Sun',
        condition: 'partly_cloudy',
        high: 32,
        low: 23,
        rainChance: 20,
        humidity: 60,
      ),
    ];
  }

  List<CropAdvice> _getMockCropAdvice() {
    return [
      CropAdvice(
        cropId: 'soybean_1',
        cropName: 'Soybean (JS-335)',
        currentStage: 'Flowering',
        daysAfterSowing: 45,
        advice:
            'Critical stage for water. Maintain soil moisture at 50-60%. Avoid water stress to prevent flower drop.',
        adviceLocal:
            'पाण्यासाठी महत्त्वाचा टप्पा. मातीतील ओलावा ५०-६०% ठेवा. फुले गळू नयेत म्हणून पाण्याचा ताण टाळा.',
      ),
      CropAdvice(
        cropId: 'cotton_1',
        cropName: 'Cotton (BT)',
        currentStage: 'Square Formation',
        daysAfterSowing: 60,
        advice:
            'Apply second dose of fertilizer. Watch for bollworm. Install pheromone traps.',
        adviceLocal:
            'दुसरा खताचा डोस द्या. बोंड अळीवर लक्ष ठेवा. फेरोमोन सापळे लावा.',
      ),
    ];
  }

  IrrigationAdvice _getMockIrrigationAdvice() {
    return IrrigationAdvice(
      nextIrrigationTime: 'Tomorrow, 6:00 AM',
      waterRequired: 25.0,
      soilMoisturePercent: 42,
      recommendation:
          'Soil moisture dropping. Irrigate early morning to avoid evaporation loss in hot weather.',
    );
  }

  List<PestAlert> _getMockPestAlerts() {
    return [
      PestAlert(
        id: '1',
        pestName: 'Spodoptera (Army Worm)',
        affectedCrop: 'Soybean',
        severity: 'high',
        prevention: 'Spray Chlorantraniliprole 18.5% SC @ 0.3 ml/L',
        treatment: 'Emamectin Benzoate 5% SG @ 0.4 g/L',
      ),
      PestAlert(
        id: '2',
        pestName: 'Thrips',
        affectedCrop: 'Onion',
        severity: 'medium',
        prevention: 'Spray Fipronil 5% SC @ 1.5 ml/L',
      ),
    ];
  }

  List<MarketTip> _getMockMarketTips() {
    return [
      MarketTip(
        cropName: 'Soybean',
        message: 'Prices rising due to export demand. Consider holding.',
        trend: 'up',
        priceChange: '+₹150',
      ),
      MarketTip(
        cropName: 'Cotton',
        message: 'New arrivals expected. Prices may stabilize.',
        trend: 'down',
        priceChange: '-₹80',
      ),
      MarketTip(
        cropName: 'Onion',
        message: 'Festival demand incoming. Hold for 2 weeks.',
        trend: 'up',
        priceChange: '+₹200',
      ),
    ];
  }
}

final advisorProvider = StateNotifierProvider<AdvisorNotifier, AdvisorState>(
  (ref) => AdvisorNotifier(),
);
