/// KisanForge AI - Weather Service
/// Real-time weather data and agricultural weather alerts

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/models/advisor_alert.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1';

  // Singleton pattern
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  /// Get current weather for location
  Future<WeatherData?> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/forecast?latitude=$latitude&longitude=$longitude'
        '&current=temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m,wind_direction_10m'
        '&timezone=auto',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseCurrentWeather(data);
      }
      return null;
    } catch (e) {
      debugPrint('Weather API error: $e');
      return null;
    }
  }

  /// Get 7-day weather forecast
  Future<List<WeatherData>> getWeatherForecast({
    required double latitude,
    required double longitude,
    int days = 7,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/forecast?latitude=$latitude&longitude=$longitude'
        '&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,weather_code,wind_speed_10m_max'
        '&timezone=auto&forecast_days=$days',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseForecast(data);
      }
      return [];
    } catch (e) {
      debugPrint('Weather forecast API error: $e');
      return [];
    }
  }

  /// Get agricultural weather alerts
  Future<List<AgriWeatherAlert>> getAgriAlerts({
    required double latitude,
    required double longitude,
    List<String>? crops,
  }) async {
    final alerts = <AgriWeatherAlert>[];

    try {
      final forecast = await getWeatherForecast(
        latitude: latitude,
        longitude: longitude,
        days: 3,
      );

      for (var i = 0; i < forecast.length; i++) {
        final weather = forecast[i];

        // Heavy rain alert
        if ((weather.rainfall ?? 0) > 30) {
          alerts.add(AgriWeatherAlert(
            type: AlertType.heavyRain,
            severity:
                (weather.rainfall ?? 0) > 50 ? Severity.high : Severity.medium,
            title: 'Heavy Rainfall Expected',
            titleLocal: 'जोरदार पाऊस अपेक्षित',
            message:
                'Expected ${weather.rainfall?.toStringAsFixed(0)}mm of rain. Avoid irrigation and secure harvested crops.',
            messageLocal:
                'अपेक्षित ${weather.rainfall?.toStringAsFixed(0)}मिमी पाऊस. सिंचन टाळा आणि कापणी केलेली पिके सुरक्षित करा.',
            daysAhead: i,
            actions: [
              'Stop irrigation',
              'Cover harvested crops',
              'Check drainage channels',
            ],
          ));
        }

        // Frost alert
        if ((weather.minTemp ?? 10) < 5) {
          alerts.add(AgriWeatherAlert(
            type: AlertType.frost,
            severity:
                (weather.minTemp ?? 10) < 2 ? Severity.critical : Severity.high,
            title: 'Frost Warning',
            titleLocal: 'दंव चेतावणी',
            message:
                'Temperature may drop to ${weather.minTemp?.toStringAsFixed(0)}°C. Protect sensitive crops.',
            messageLocal:
                'तापमान ${weather.minTemp?.toStringAsFixed(0)}°C पर्यंत घसरू शकते. संवेदनशील पिके वाचवा.',
            daysAhead: i,
            actions: [
              'Cover sensitive plants',
              'Use mulching',
              'Irrigate before frost',
            ],
          ));
        }

        // Heat wave alert
        if ((weather.maxTemp ?? 30) > 40) {
          alerts.add(AgriWeatherAlert(
            type: AlertType.heatWave,
            severity: (weather.maxTemp ?? 30) > 45
                ? Severity.critical
                : Severity.high,
            title: 'Heat Wave Alert',
            titleLocal: 'उष्णतेची लाट सूचना',
            message:
                'Temperature may reach ${weather.maxTemp?.toStringAsFixed(0)}°C. Increase irrigation frequency.',
            messageLocal:
                'तापमान ${weather.maxTemp?.toStringAsFixed(0)}°C पर्यंत पोहोचू शकते. सिंचनाची वारंवारता वाढवा.',
            daysAhead: i,
            actions: [
              'Increase irrigation',
              'Apply mulching',
              'Provide shade for sensitive crops',
            ],
          ));
        }

        // High wind alert
        if ((weather.windSpeed ?? 0) > 40) {
          alerts.add(AgriWeatherAlert(
            type: AlertType.highWind,
            severity:
                (weather.windSpeed ?? 0) > 60 ? Severity.high : Severity.medium,
            title: 'Strong Wind Warning',
            titleLocal: 'तीव्र वारा चेतावणी',
            message:
                'Wind speeds up to ${weather.windSpeed?.toStringAsFixed(0)} km/h. Secure stakes and supports.',
            messageLocal:
                'वाऱ्याचा वेग ${weather.windSpeed?.toStringAsFixed(0)} किमी/तास पर्यंत. आधार आणि स्टेक्स सुरक्षित करा.',
            daysAhead: i,
            actions: [
              'Secure plant supports',
              'Avoid spraying pesticides',
              'Protect greenhouse structures',
            ],
          ));
        }

        // Ideal spray conditions
        final isIdealForSpraying = (weather.rainfall ?? 0) < 5 &&
            (weather.windSpeed ?? 0) < 15 &&
            (weather.maxTemp ?? 30) < 35;

        if (isIdealForSpraying && i == 0) {
          alerts.add(AgriWeatherAlert(
            type: AlertType.idealConditions,
            severity: Severity.info,
            title: 'Ideal Spraying Conditions',
            titleLocal: 'फवारणीसाठी आदर्श परिस्थिती',
            message:
                'Good day for pesticide/fertilizer application. Low wind and no rain expected.',
            messageLocal:
                'कीटकनाशक/खत वापरासाठी चांगला दिवस. कमी वारा आणि पाऊस अपेक्षित नाही.',
            daysAhead: i,
            actions: [
              'Apply pending sprays',
              'Spray early morning or late evening',
            ],
          ));
        }
      }
    } catch (e) {
      debugPrint('Agri alerts error: $e');
    }

    return alerts;
  }

  /// Get soil moisture recommendation based on weather
  SoilMoistureRecommendation getSoilMoistureRecommendation({
    required double currentMoisture,
    required WeatherData weather,
    required String cropType,
  }) {
    // Ideal moisture ranges by crop type
    final idealRange = _getIdealMoistureRange(cropType);

    double targetMoisture = idealRange['optimal']!;
    String recommendation = '';
    String recommendationLocal = '';
    bool shouldIrrigate = false;

    // Adjust for expected rainfall
    if ((weather.rainfall ?? 0) > 10) {
      targetMoisture -= 10;
      recommendation = 'Rain expected. Skip or reduce irrigation.';
      recommendationLocal = 'पाऊस अपेक्षित. सिंचन टाळा किंवा कमी करा.';
    } else if (currentMoisture < idealRange['min']!) {
      shouldIrrigate = true;
      recommendation = 'Soil moisture is low. Irrigate soon.';
      recommendationLocal = 'जमिनीतील ओलावा कमी आहे. लवकर सिंचन करा.';
    } else if (currentMoisture > idealRange['max']!) {
      recommendation = 'Soil moisture is high. No irrigation needed.';
      recommendationLocal = 'जमिनीतील ओलावा जास्त आहे. सिंचन आवश्यक नाही.';
    } else {
      recommendation = 'Soil moisture is optimal.';
      recommendationLocal = 'जमिनीतील ओलावा योग्य आहे.';
    }

    // Adjust for temperature
    if (weather.temperature > 35 && shouldIrrigate) {
      recommendation += ' High temperature - irrigate in evening.';
      recommendationLocal += ' उच्च तापमान - संध्याकाळी सिंचन करा.';
    }

    return SoilMoistureRecommendation(
      currentMoisture: currentMoisture,
      targetMoisture: targetMoisture,
      shouldIrrigate: shouldIrrigate,
      recommendation: recommendation,
      recommendationLocal: recommendationLocal,
      idealRange: idealRange,
    );
  }

  Map<String, double> _getIdealMoistureRange(String cropType) {
    switch (cropType.toLowerCase()) {
      case 'rice':
      case 'paddy':
        return {'min': 60, 'optimal': 70, 'max': 85};
      case 'wheat':
        return {'min': 40, 'optimal': 50, 'max': 65};
      case 'cotton':
        return {'min': 35, 'optimal': 45, 'max': 60};
      case 'soybean':
        return {'min': 40, 'optimal': 55, 'max': 70};
      case 'sugarcane':
        return {'min': 50, 'optimal': 65, 'max': 80};
      case 'vegetables':
        return {'min': 50, 'optimal': 60, 'max': 75};
      default:
        return {'min': 40, 'optimal': 55, 'max': 70};
    }
  }

  WeatherData _parseCurrentWeather(Map<String, dynamic> data) {
    final current = data['current'] ?? {};

    return WeatherData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      farmId: '',
      temperature: (current['temperature_2m'] ?? 25).toDouble(),
      humidity: (current['relative_humidity_2m'] ?? 50).toDouble(),
      rainfall: (current['precipitation'] ?? 0).toDouble(),
      windSpeed: (current['wind_speed_10m'] ?? 0).toDouble(),
      windDirection: _getWindDirection(current['wind_direction_10m'] ?? 0),
      condition: _getWeatherCondition(current['weather_code'] ?? 0),
      iconCode: _getWeatherIcon(current['weather_code'] ?? 0),
      forecastDate: DateTime.now(),
      fetchedAt: DateTime.now(),
    );
  }

  List<WeatherData> _parseForecast(Map<String, dynamic> data) {
    final daily = data['daily'] ?? {};
    final dates = List<String>.from(daily['time'] ?? []);
    final maxTemps = List<num>.from(daily['temperature_2m_max'] ?? []);
    final minTemps = List<num>.from(daily['temperature_2m_min'] ?? []);
    final precipitation = List<num>.from(daily['precipitation_sum'] ?? []);
    final weatherCodes = List<int>.from(daily['weather_code'] ?? []);
    final windSpeeds = List<num>.from(daily['wind_speed_10m_max'] ?? []);

    final forecast = <WeatherData>[];
    for (var i = 0; i < dates.length; i++) {
      forecast.add(WeatherData(
        id: '${DateTime.now().millisecondsSinceEpoch}_$i',
        farmId: '',
        temperature: ((maxTemps[i] + minTemps[i]) / 2).toDouble(),
        humidity: 50, // Not available in this API
        rainfall: precipitation[i].toDouble(),
        windSpeed: windSpeeds[i].toDouble(),
        condition: _getWeatherCondition(weatherCodes[i]),
        iconCode: _getWeatherIcon(weatherCodes[i]),
        forecastDate: DateTime.parse(dates[i]),
        minTemp: minTemps[i].toDouble(),
        maxTemp: maxTemps[i].toDouble(),
        fetchedAt: DateTime.now(),
      ));
    }

    return forecast;
  }

  String _getWeatherCondition(int code) {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  String _getWeatherIcon(int code) {
    if (code == 0) return 'sunny';
    if (code <= 3) return 'partly_cloudy';
    if (code <= 48) return 'foggy';
    if (code <= 67) return 'rainy';
    if (code <= 77) return 'snowy';
    if (code <= 82) return 'rainy';
    if (code <= 99) return 'thunderstorm';
    return 'cloudy';
  }

  String _getWindDirection(num degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees + 22.5) / 45).floor() % 8;
    return directions[index];
  }
}

// Data classes
enum AlertType {
  heavyRain,
  frost,
  heatWave,
  highWind,
  drought,
  idealConditions,
}

enum Severity {
  info,
  low,
  medium,
  high,
  critical,
}

class AgriWeatherAlert {
  final AlertType type;
  final Severity severity;
  final String title;
  final String titleLocal;
  final String message;
  final String messageLocal;
  final int daysAhead;
  final List<String> actions;

  AgriWeatherAlert({
    required this.type,
    required this.severity,
    required this.title,
    required this.titleLocal,
    required this.message,
    required this.messageLocal,
    required this.daysAhead,
    this.actions = const [],
  });
}

class SoilMoistureRecommendation {
  final double currentMoisture;
  final double targetMoisture;
  final bool shouldIrrigate;
  final String recommendation;
  final String recommendationLocal;
  final Map<String, double> idealRange;

  SoilMoistureRecommendation({
    required this.currentMoisture,
    required this.targetMoisture,
    required this.shouldIrrigate,
    required this.recommendation,
    required this.recommendationLocal,
    required this.idealRange,
  });
}
