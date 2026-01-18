/// KisanForge AI - Crop Event Model
/// Data model for crop calendar events

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'crop_event.g.dart';

@HiveType(typeId: 16)
class CropEvent extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmId;

  @HiveField(2)
  final String? plotId;

  @HiveField(3)
  final String cropName;

  @HiveField(4)
  final CropEventType eventType;

  @HiveField(5)
  final String title;

  @HiveField(6)
  final String? description;

  @HiveField(7)
  final DateTime scheduledDate;

  @HiveField(8)
  final DateTime? completedDate;

  @HiveField(9)
  final CropEventStatus status;

  @HiveField(10)
  final CropEventPriority priority;

  @HiveField(11)
  final List<String> reminders;

  @HiveField(12)
  final String? notes;

  @HiveField(13)
  final bool isAiGenerated;

  @HiveField(14)
  final double? estimatedCost;

  @HiveField(15)
  final double? actualCost;

  @HiveField(16)
  final DateTime createdAt;

  const CropEvent({
    required this.id,
    required this.farmId,
    this.plotId,
    required this.cropName,
    required this.eventType,
    required this.title,
    this.description,
    required this.scheduledDate,
    this.completedDate,
    this.status = CropEventStatus.pending,
    this.priority = CropEventPriority.medium,
    this.reminders = const [],
    this.notes,
    this.isAiGenerated = false,
    this.estimatedCost,
    this.actualCost,
    required this.createdAt,
  });

  CropEvent copyWith({
    String? id,
    String? farmId,
    String? plotId,
    String? cropName,
    CropEventType? eventType,
    String? title,
    String? description,
    DateTime? scheduledDate,
    DateTime? completedDate,
    CropEventStatus? status,
    CropEventPriority? priority,
    List<String>? reminders,
    String? notes,
    bool? isAiGenerated,
    double? estimatedCost,
    double? actualCost,
    DateTime? createdAt,
  }) {
    return CropEvent(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      plotId: plotId ?? this.plotId,
      cropName: cropName ?? this.cropName,
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedDate: completedDate ?? this.completedDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      reminders: reminders ?? this.reminders,
      notes: notes ?? this.notes,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'plotId': plotId,
      'cropName': cropName,
      'eventType': eventType.index,
      'title': title,
      'description': description,
      'scheduledDate': scheduledDate.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'status': status.index,
      'priority': priority.index,
      'reminders': reminders,
      'notes': notes,
      'isAiGenerated': isAiGenerated,
      'estimatedCost': estimatedCost,
      'actualCost': actualCost,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CropEvent.fromJson(Map<String, dynamic> json) {
    return CropEvent(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      plotId: json['plotId'] as String?,
      cropName: json['cropName'] as String,
      eventType: CropEventType.values[json['eventType'] as int],
      title: json['title'] as String,
      description: json['description'] as String?,
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
      completedDate: json['completedDate'] != null
          ? DateTime.parse(json['completedDate'] as String)
          : null,
      status: CropEventStatus.values[json['status'] as int],
      priority: CropEventPriority.values[json['priority'] as int],
      reminders:
          (json['reminders'] as List<dynamic>?)?.cast<String>() ?? [],
      notes: json['notes'] as String?,
      isAiGenerated: json['isAiGenerated'] as bool? ?? false,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      actualCost: (json['actualCost'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        farmId,
        plotId,
        cropName,
        eventType,
        title,
        description,
        scheduledDate,
        completedDate,
        status,
        priority,
        reminders,
        notes,
        isAiGenerated,
        estimatedCost,
        actualCost,
        createdAt,
      ];
}

@HiveType(typeId: 17)
enum CropEventType {
  @HiveField(0)
  soilPreparation,
  @HiveField(1)
  sowing,
  @HiveField(2)
  transplanting,
  @HiveField(3)
  irrigation,
  @HiveField(4)
  fertilizing,
  @HiveField(5)
  pesticide,
  @HiveField(6)
  weeding,
  @HiveField(7)
  pruning,
  @HiveField(8)
  harvesting,
  @HiveField(9)
  soilTesting,
  @HiveField(10)
  inspection,
  @HiveField(11)
  other,
}

@HiveType(typeId: 18)
enum CropEventStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
  @HiveField(3)
  skipped,
  @HiveField(4)
  overdue,
}

@HiveType(typeId: 19)
enum CropEventPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
  @HiveField(3)
  critical,
}

extension CropEventTypeExtension on CropEventType {
  String get displayName {
    switch (this) {
      case CropEventType.soilPreparation:
        return 'Soil Preparation';
      case CropEventType.sowing:
        return 'Sowing';
      case CropEventType.transplanting:
        return 'Transplanting';
      case CropEventType.irrigation:
        return 'Irrigation';
      case CropEventType.fertilizing:
        return 'Fertilizing';
      case CropEventType.pesticide:
        return 'Pesticide Application';
      case CropEventType.weeding:
        return 'Weeding';
      case CropEventType.pruning:
        return 'Pruning';
      case CropEventType.harvesting:
        return 'Harvesting';
      case CropEventType.soilTesting:
        return 'Soil Testing';
      case CropEventType.inspection:
        return 'Crop Inspection';
      case CropEventType.other:
        return 'Other';
    }
  }

  String get localName {
    switch (this) {
      case CropEventType.soilPreparation:
        return 'माती तयारी';
      case CropEventType.sowing:
        return 'पेरणी';
      case CropEventType.transplanting:
        return 'पुनर्लागवड';
      case CropEventType.irrigation:
        return 'सिंचन';
      case CropEventType.fertilizing:
        return 'खत देणे';
      case CropEventType.pesticide:
        return 'कीटकनाशक';
      case CropEventType.weeding:
        return 'तण काढणे';
      case CropEventType.pruning:
        return 'छाटणी';
      case CropEventType.harvesting:
        return 'कापणी';
      case CropEventType.soilTesting:
        return 'माती परीक्षण';
      case CropEventType.inspection:
        return 'पीक तपासणी';
      case CropEventType.other:
        return 'इतर';
    }
  }

  String get icon {
    switch (this) {
      case CropEventType.soilPreparation:
        return '🚜';
      case CropEventType.sowing:
        return '🌱';
      case CropEventType.transplanting:
        return '🌿';
      case CropEventType.irrigation:
        return '💧';
      case CropEventType.fertilizing:
        return '🧪';
      case CropEventType.pesticide:
        return '🐛';
      case CropEventType.weeding:
        return '🌾';
      case CropEventType.pruning:
        return '✂️';
      case CropEventType.harvesting:
        return '🌾';
      case CropEventType.soilTesting:
        return '🔬';
      case CropEventType.inspection:
        return '🔍';
      case CropEventType.other:
        return '📋';
    }
  }
}

extension CropEventStatusExtension on CropEventStatus {
  String get displayName {
    switch (this) {
      case CropEventStatus.pending:
        return 'Pending';
      case CropEventStatus.inProgress:
        return 'In Progress';
      case CropEventStatus.completed:
        return 'Completed';
      case CropEventStatus.skipped:
        return 'Skipped';
      case CropEventStatus.overdue:
        return 'Overdue';
    }
  }
}

extension CropEventPriorityExtension on CropEventPriority {
  String get displayName {
    switch (this) {
      case CropEventPriority.low:
        return 'Low';
      case CropEventPriority.medium:
        return 'Medium';
      case CropEventPriority.high:
        return 'High';
      case CropEventPriority.critical:
        return 'Critical';
    }
  }
}
