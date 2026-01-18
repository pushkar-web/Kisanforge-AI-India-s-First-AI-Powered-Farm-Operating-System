/// KisanForge AI - Weather Alert Model
/// Data model for weather alerts and forecasts

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'weather_alert.g.dart';

@HiveType(typeId: 12)
class WeatherAlert extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final WeatherSeverity severity;

  @HiveField(4)
  final WeatherAlertType alertType;

  @HiveField(5)
  final DateTime startTime;

  @HiveField(6)
  final DateTime endTime;

  @HiveField(7)
  final String? affectedArea;

  @HiveField(8)
  final List<String> recommendations;

  @HiveField(9)
  final bool isRead;

  @HiveField(10)
  final DateTime createdAt;

  const WeatherAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.alertType,
    required this.startTime,
    required this.endTime,
    this.affectedArea,
    this.recommendations = const [],
    this.isRead = false,
    required this.createdAt,
  });

  WeatherAlert copyWith({
    String? id,
    String? title,
    String? description,
    WeatherSeverity? severity,
    WeatherAlertType? alertType,
    DateTime? startTime,
    DateTime? endTime,
    String? affectedArea,
    List<String>? recommendations,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return WeatherAlert(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      alertType: alertType ?? this.alertType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      affectedArea: affectedArea ?? this.affectedArea,
      recommendations: recommendations ?? this.recommendations,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'severity': severity.index,
      'alertType': alertType.index,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'affectedArea': affectedArea,
      'recommendations': recommendations,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WeatherAlert.fromJson(Map<String, dynamic> json) {
    return WeatherAlert(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      severity: WeatherSeverity.values[json['severity'] as int],
      alertType: WeatherAlertType.values[json['alertType'] as int],
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      affectedArea: json['affectedArea'] as String?,
      recommendations:
          (json['recommendations'] as List<dynamic>?)?.cast<String>() ?? [],
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        severity,
        alertType,
        startTime,
        endTime,
        affectedArea,
        recommendations,
        isRead,
        createdAt,
      ];
}

@HiveType(typeId: 13)
enum WeatherSeverity {
  @HiveField(0)
  normal,
  @HiveField(1)
  advisory,
  @HiveField(2)
  watch,
  @HiveField(3)
  warning,
  @HiveField(4)
  severe,
  @HiveField(5)
  extreme,
}

@HiveType(typeId: 14)
enum WeatherAlertType {
  @HiveField(0)
  rain,
  @HiveField(1)
  storm,
  @HiveField(2)
  heatwave,
  @HiveField(3)
  coldwave,
  @HiveField(4)
  frost,
  @HiveField(5)
  hail,
  @HiveField(6)
  flood,
  @HiveField(7)
  drought,
  @HiveField(8)
  wind,
  @HiveField(9)
  fog,
}

/// Weather forecast data model
@HiveType(typeId: 15)
class WeatherForecast extends Equatable {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final double tempMin;

  @HiveField(2)
  final double tempMax;

  @HiveField(3)
  final double humidity;

  @HiveField(4)
  final double windSpeed;

  @HiveField(5)
  final String condition;

  @HiveField(6)
  final String icon;

  @HiveField(7)
  final double rainProbability;

  @HiveField(8)
  final double? rainfall;

  const WeatherForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.icon,
    required this.rainProbability,
    this.rainfall,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'tempMin': tempMin,
      'tempMax': tempMax,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'condition': condition,
      'icon': icon,
      'rainProbability': rainProbability,
      'rainfall': rainfall,
    };
  }

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    return WeatherForecast(
      date: DateTime.parse(json['date'] as String),
      tempMin: (json['tempMin'] as num).toDouble(),
      tempMax: (json['tempMax'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      windSpeed: (json['windSpeed'] as num).toDouble(),
      condition: json['condition'] as String,
      icon: json['icon'] as String,
      rainProbability: (json['rainProbability'] as num).toDouble(),
      rainfall: (json['rainfall'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [
        date,
        tempMin,
        tempMax,
        humidity,
        windSpeed,
        condition,
        icon,
        rainProbability,
        rainfall,
      ];
}

extension WeatherSeverityExtension on WeatherSeverity {
  String get displayName {
    switch (this) {
      case WeatherSeverity.normal:
        return 'Normal';
      case WeatherSeverity.advisory:
        return 'Advisory';
      case WeatherSeverity.watch:
        return 'Watch';
      case WeatherSeverity.warning:
        return 'Warning';
      case WeatherSeverity.severe:
        return 'Severe';
      case WeatherSeverity.extreme:
        return 'Extreme';
    }
  }

  String get localName {
    switch (this) {
      case WeatherSeverity.normal:
        return 'सामान्य';
      case WeatherSeverity.advisory:
        return 'सल्लागार';
      case WeatherSeverity.watch:
        return 'निगराणी';
      case WeatherSeverity.warning:
        return 'चेतावनी';
      case WeatherSeverity.severe:
        return 'गंभीर';
      case WeatherSeverity.extreme:
        return 'अत्यंत गंभीर';
    }
  }
}

extension WeatherAlertTypeExtension on WeatherAlertType {
  String get displayName {
    switch (this) {
      case WeatherAlertType.rain:
        return 'Heavy Rain';
      case WeatherAlertType.storm:
        return 'Storm';
      case WeatherAlertType.heatwave:
        return 'Heat Wave';
      case WeatherAlertType.coldwave:
        return 'Cold Wave';
      case WeatherAlertType.frost:
        return 'Frost';
      case WeatherAlertType.hail:
        return 'Hailstorm';
      case WeatherAlertType.flood:
        return 'Flood';
      case WeatherAlertType.drought:
        return 'Drought';
      case WeatherAlertType.wind:
        return 'High Winds';
      case WeatherAlertType.fog:
        return 'Dense Fog';
    }
  }

  String get icon {
    switch (this) {
      case WeatherAlertType.rain:
        return '🌧️';
      case WeatherAlertType.storm:
        return '⛈️';
      case WeatherAlertType.heatwave:
        return '🌡️';
      case WeatherAlertType.coldwave:
        return '❄️';
      case WeatherAlertType.frost:
        return '🥶';
      case WeatherAlertType.hail:
        return '🌨️';
      case WeatherAlertType.flood:
        return '🌊';
      case WeatherAlertType.drought:
        return '☀️';
      case WeatherAlertType.wind:
        return '💨';
      case WeatherAlertType.fog:
        return '🌫️';
    }
  }
}
