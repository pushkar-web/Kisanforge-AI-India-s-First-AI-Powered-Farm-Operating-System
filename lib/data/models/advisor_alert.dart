/// KisanForge AI - Advisor Alert Model
/// Daily farming recommendations and alerts

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'advisor_alert.g.dart';

@HiveType(typeId: HiveTypeIds.advisorAlert)
class AdvisorAlert extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmId;

  @HiveField(2)
  final String userId;

  @HiveField(3)
  final String alertType; // irrigation, fertilizer, weather, pest, harvest, market

  @HiveField(4)
  final String priority; // low, medium, high, critical

  @HiveField(5)
  final String title;

  @HiveField(6)
  final String titleLocal;

  @HiveField(7)
  final String message;

  @HiveField(8)
  final String messageLocal;

  @HiveField(9)
  final String? actionRequired;

  @HiveField(10)
  final String? actionRequiredLocal;

  @HiveField(11)
  final String? cropName;

  @HiveField(12)
  final Map<String, dynamic>? metadata;

  @HiveField(13)
  final DateTime scheduledFor;

  @HiveField(14)
  final DateTime? completedAt;

  @HiveField(15)
  final bool isRead;

  @HiveField(16)
  final bool isCompleted;

  @HiveField(17)
  final bool isDismissed;

  @HiveField(18)
  final DateTime createdAt;

  @HiveField(19)
  final DateTime expiresAt;

  @HiveField(20)
  final bool isSynced;

  AdvisorAlert({
    required this.id,
    required this.farmId,
    required this.userId,
    required this.alertType,
    required this.priority,
    required this.title,
    required this.titleLocal,
    required this.message,
    required this.messageLocal,
    this.actionRequired,
    this.actionRequiredLocal,
    this.cropName,
    this.metadata,
    required this.scheduledFor,
    this.completedAt,
    this.isRead = false,
    this.isCompleted = false,
    this.isDismissed = false,
    required this.createdAt,
    required this.expiresAt,
    this.isSynced = false,
  });

  factory AdvisorAlert.fromJson(Map<String, dynamic> json) {
    return AdvisorAlert(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      userId: json['userId'] as String,
      alertType: json['alertType'] as String,
      priority: json['priority'] as String,
      title: json['title'] as String,
      titleLocal: json['titleLocal'] as String,
      message: json['message'] as String,
      messageLocal: json['messageLocal'] as String,
      actionRequired: json['actionRequired'] as String?,
      actionRequiredLocal: json['actionRequiredLocal'] as String?,
      cropName: json['cropName'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      scheduledFor: DateTime.parse(json['scheduledFor'] as String),
      completedAt:
          json['completedAt'] != null
              ? DateTime.parse(json['completedAt'] as String)
              : null,
      isRead: json['isRead'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isDismissed: json['isDismissed'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'userId': userId,
      'alertType': alertType,
      'priority': priority,
      'title': title,
      'titleLocal': titleLocal,
      'message': message,
      'messageLocal': messageLocal,
      'actionRequired': actionRequired,
      'actionRequiredLocal': actionRequiredLocal,
      'cropName': cropName,
      'metadata': metadata,
      'scheduledFor': scheduledFor.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'isRead': isRead,
      'isCompleted': isCompleted,
      'isDismissed': isDismissed,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  AdvisorAlert copyWith({
    String? id,
    String? farmId,
    String? userId,
    String? alertType,
    String? priority,
    String? title,
    String? titleLocal,
    String? message,
    String? messageLocal,
    String? actionRequired,
    String? actionRequiredLocal,
    String? cropName,
    Map<String, dynamic>? metadata,
    DateTime? scheduledFor,
    DateTime? completedAt,
    bool? isRead,
    bool? isCompleted,
    bool? isDismissed,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isSynced,
  }) {
    return AdvisorAlert(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      userId: userId ?? this.userId,
      alertType: alertType ?? this.alertType,
      priority: priority ?? this.priority,
      title: title ?? this.title,
      titleLocal: titleLocal ?? this.titleLocal,
      message: message ?? this.message,
      messageLocal: messageLocal ?? this.messageLocal,
      actionRequired: actionRequired ?? this.actionRequired,
      actionRequiredLocal: actionRequiredLocal ?? this.actionRequiredLocal,
      cropName: cropName ?? this.cropName,
      metadata: metadata ?? this.metadata,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      completedAt: completedAt ?? this.completedAt,
      isRead: isRead ?? this.isRead,
      isCompleted: isCompleted ?? this.isCompleted,
      isDismissed: isDismissed ?? this.isDismissed,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isActive => !isExpired && !isDismissed && !isCompleted;
  bool get isCritical => priority == 'critical';
  bool get isHighPriority => priority == 'high' || priority == 'critical';
}

/// Weather Data for alerts
@HiveType(typeId: HiveTypeIds.weatherData)
class WeatherData {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmId;

  @HiveField(2)
  final double temperature;

  @HiveField(3)
  final double humidity;

  @HiveField(4)
  final double? rainfall;

  @HiveField(5)
  final double? windSpeed;

  @HiveField(6)
  final String? windDirection;

  @HiveField(7)
  final String condition;

  @HiveField(8)
  final String? conditionLocal;

  @HiveField(9)
  final String? iconCode;

  @HiveField(10)
  final DateTime forecastDate;

  @HiveField(11)
  final double? minTemp;

  @HiveField(12)
  final double? maxTemp;

  @HiveField(13)
  final double? soilMoisture;

  @HiveField(14)
  final String? farmingAdvice;

  @HiveField(15)
  final String? farmingAdviceLocal;

  @HiveField(16)
  final DateTime fetchedAt;

  WeatherData({
    required this.id,
    required this.farmId,
    required this.temperature,
    required this.humidity,
    this.rainfall,
    this.windSpeed,
    this.windDirection,
    required this.condition,
    this.conditionLocal,
    this.iconCode,
    required this.forecastDate,
    this.minTemp,
    this.maxTemp,
    this.soilMoisture,
    this.farmingAdvice,
    this.farmingAdviceLocal,
    required this.fetchedAt,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      rainfall: (json['rainfall'] as num?)?.toDouble(),
      windSpeed: (json['windSpeed'] as num?)?.toDouble(),
      windDirection: json['windDirection'] as String?,
      condition: json['condition'] as String,
      conditionLocal: json['conditionLocal'] as String?,
      iconCode: json['iconCode'] as String?,
      forecastDate: DateTime.parse(json['forecastDate'] as String),
      minTemp: (json['minTemp'] as num?)?.toDouble(),
      maxTemp: (json['maxTemp'] as num?)?.toDouble(),
      soilMoisture: (json['soilMoisture'] as num?)?.toDouble(),
      farmingAdvice: json['farmingAdvice'] as String?,
      farmingAdviceLocal: json['farmingAdviceLocal'] as String?,
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'temperature': temperature,
      'humidity': humidity,
      'rainfall': rainfall,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'condition': condition,
      'conditionLocal': conditionLocal,
      'iconCode': iconCode,
      'forecastDate': forecastDate.toIso8601String(),
      'minTemp': minTemp,
      'maxTemp': maxTemp,
      'soilMoisture': soilMoisture,
      'farmingAdvice': farmingAdvice,
      'farmingAdviceLocal': farmingAdviceLocal,
      'fetchedAt': fetchedAt.toIso8601String(),
    };
  }

  bool get isRainy => condition.toLowerCase().contains('rain');
  bool get isHot => temperature > 35;
  bool get isIdealForIrrigation => !isRainy && humidity < 70;
}
