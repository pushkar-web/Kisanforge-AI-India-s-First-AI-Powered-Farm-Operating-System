/// KisanForge AI - Irrigation Schedule Model
/// Data model for water management and irrigation scheduling

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'irrigation_schedule.g.dart';

@HiveType(typeId: 24)
class IrrigationSchedule extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmId;

  @HiveField(2)
  final String? plotId;

  @HiveField(3)
  final String cropName;

  @HiveField(4)
  final IrrigationType irrigationType;

  @HiveField(5)
  final DateTime scheduledTime;

  @HiveField(6)
  final int durationMinutes;

  @HiveField(7)
  final double? waterQuantityLiters;

  @HiveField(8)
  final IrrigationStatus status;

  @HiveField(9)
  final bool isRecurring;

  @HiveField(10)
  final RecurrencePattern? recurrence;

  @HiveField(11)
  final double? soilMoistureLevel;

  @HiveField(12)
  final bool isAiRecommended;

  @HiveField(13)
  final String? aiRecommendationReason;

  @HiveField(14)
  final DateTime? completedAt;

  @HiveField(15)
  final double? actualWaterUsed;

  @HiveField(16)
  final String? notes;

  @HiveField(17)
  final DateTime createdAt;

  const IrrigationSchedule({
    required this.id,
    required this.farmId,
    this.plotId,
    required this.cropName,
    required this.irrigationType,
    required this.scheduledTime,
    required this.durationMinutes,
    this.waterQuantityLiters,
    this.status = IrrigationStatus.scheduled,
    this.isRecurring = false,
    this.recurrence,
    this.soilMoistureLevel,
    this.isAiRecommended = false,
    this.aiRecommendationReason,
    this.completedAt,
    this.actualWaterUsed,
    this.notes,
    required this.createdAt,
  });

  IrrigationSchedule copyWith({
    String? id,
    String? farmId,
    String? plotId,
    String? cropName,
    IrrigationType? irrigationType,
    DateTime? scheduledTime,
    int? durationMinutes,
    double? waterQuantityLiters,
    IrrigationStatus? status,
    bool? isRecurring,
    RecurrencePattern? recurrence,
    double? soilMoistureLevel,
    bool? isAiRecommended,
    String? aiRecommendationReason,
    DateTime? completedAt,
    double? actualWaterUsed,
    String? notes,
    DateTime? createdAt,
  }) {
    return IrrigationSchedule(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      plotId: plotId ?? this.plotId,
      cropName: cropName ?? this.cropName,
      irrigationType: irrigationType ?? this.irrigationType,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      waterQuantityLiters: waterQuantityLiters ?? this.waterQuantityLiters,
      status: status ?? this.status,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrence: recurrence ?? this.recurrence,
      soilMoistureLevel: soilMoistureLevel ?? this.soilMoistureLevel,
      isAiRecommended: isAiRecommended ?? this.isAiRecommended,
      aiRecommendationReason:
          aiRecommendationReason ?? this.aiRecommendationReason,
      completedAt: completedAt ?? this.completedAt,
      actualWaterUsed: actualWaterUsed ?? this.actualWaterUsed,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'plotId': plotId,
      'cropName': cropName,
      'irrigationType': irrigationType.index,
      'scheduledTime': scheduledTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'waterQuantityLiters': waterQuantityLiters,
      'status': status.index,
      'isRecurring': isRecurring,
      'recurrence': recurrence?.index,
      'soilMoistureLevel': soilMoistureLevel,
      'isAiRecommended': isAiRecommended,
      'aiRecommendationReason': aiRecommendationReason,
      'completedAt': completedAt?.toIso8601String(),
      'actualWaterUsed': actualWaterUsed,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory IrrigationSchedule.fromJson(Map<String, dynamic> json) {
    return IrrigationSchedule(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      plotId: json['plotId'] as String?,
      cropName: json['cropName'] as String,
      irrigationType: IrrigationType.values[json['irrigationType'] as int],
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      durationMinutes: json['durationMinutes'] as int,
      waterQuantityLiters: (json['waterQuantityLiters'] as num?)?.toDouble(),
      status: IrrigationStatus.values[json['status'] as int? ?? 0],
      isRecurring: json['isRecurring'] as bool? ?? false,
      recurrence: json['recurrence'] != null
          ? RecurrencePattern.values[json['recurrence'] as int]
          : null,
      soilMoistureLevel: (json['soilMoistureLevel'] as num?)?.toDouble(),
      isAiRecommended: json['isAiRecommended'] as bool? ?? false,
      aiRecommendationReason: json['aiRecommendationReason'] as String?,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      actualWaterUsed: (json['actualWaterUsed'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        farmId,
        plotId,
        cropName,
        irrigationType,
        scheduledTime,
        durationMinutes,
        waterQuantityLiters,
        status,
        isRecurring,
        recurrence,
        soilMoistureLevel,
        isAiRecommended,
        aiRecommendationReason,
        completedAt,
        actualWaterUsed,
        notes,
        createdAt,
      ];
}

@HiveType(typeId: 25)
enum IrrigationType {
  @HiveField(0)
  drip,
  @HiveField(1)
  sprinkler,
  @HiveField(2)
  flood,
  @HiveField(3)
  furrow,
  @HiveField(4)
  manual,
  @HiveField(5)
  centerPivot,
}

@HiveType(typeId: 26)
enum IrrigationStatus {
  @HiveField(0)
  scheduled,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
  @HiveField(3)
  skipped,
  @HiveField(4)
  cancelled,
}

@HiveType(typeId: 27)
enum RecurrencePattern {
  @HiveField(0)
  daily,
  @HiveField(1)
  everyOtherDay,
  @HiveField(2)
  twiceWeekly,
  @HiveField(3)
  weekly,
  @HiveField(4)
  biweekly,
  @HiveField(5)
  custom,
}

extension IrrigationTypeExtension on IrrigationType {
  String get displayName {
    switch (this) {
      case IrrigationType.drip:
        return 'Drip Irrigation';
      case IrrigationType.sprinkler:
        return 'Sprinkler';
      case IrrigationType.flood:
        return 'Flood Irrigation';
      case IrrigationType.furrow:
        return 'Furrow Irrigation';
      case IrrigationType.manual:
        return 'Manual Watering';
      case IrrigationType.centerPivot:
        return 'Center Pivot';
    }
  }

  String get localName {
    switch (this) {
      case IrrigationType.drip:
        return 'ठिबक सिंचन';
      case IrrigationType.sprinkler:
        return 'तुषार सिंचन';
      case IrrigationType.flood:
        return 'पूर सिंचन';
      case IrrigationType.furrow:
        return 'सरी सिंचन';
      case IrrigationType.manual:
        return 'हाताने पाणी';
      case IrrigationType.centerPivot:
        return 'सेंटर पिव्होट';
    }
  }

  String get icon {
    switch (this) {
      case IrrigationType.drip:
        return '💧';
      case IrrigationType.sprinkler:
        return '🌧️';
      case IrrigationType.flood:
        return '🌊';
      case IrrigationType.furrow:
        return '〰️';
      case IrrigationType.manual:
        return '🚿';
      case IrrigationType.centerPivot:
        return '🔄';
    }
  }
}

extension IrrigationStatusExtension on IrrigationStatus {
  String get displayName {
    switch (this) {
      case IrrigationStatus.scheduled:
        return 'Scheduled';
      case IrrigationStatus.inProgress:
        return 'In Progress';
      case IrrigationStatus.completed:
        return 'Completed';
      case IrrigationStatus.skipped:
        return 'Skipped';
      case IrrigationStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Water usage summary for analytics
class WaterUsageSummary extends Equatable {
  final double totalUsageLiters;
  final double averageDailyUsage;
  final int irrigationCount;
  final Map<IrrigationType, double> usageByType;
  final DateTime periodStart;
  final DateTime periodEnd;

  const WaterUsageSummary({
    required this.totalUsageLiters,
    required this.averageDailyUsage,
    required this.irrigationCount,
    required this.usageByType,
    required this.periodStart,
    required this.periodEnd,
  });

  @override
  List<Object?> get props => [
        totalUsageLiters,
        averageDailyUsage,
        irrigationCount,
        usageByType,
        periodStart,
        periodEnd,
      ];
}
