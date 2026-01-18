/// KisanForge AI - Crop Health Model
/// Disease diagnosis and crop health tracking with offline support

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'crop_health.g.dart';

@HiveType(typeId: HiveTypeIds.cropHealth)
class CropHealth extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmId;

  @HiveField(2)
  final String userId;

  @HiveField(3)
  final String cropName;

  @HiveField(4)
  final String imageLocalPath;

  @HiveField(5)
  final String? imageUrl;

  @HiveField(6)
  final DiagnosisResult? diagnosis;

  @HiveField(7)
  final String status; // pending, analyzing, completed, failed

  @HiveField(8)
  final DateTime capturedAt;

  @HiveField(9)
  final DateTime? analyzedAt;

  @HiveField(10)
  final double? latitude;

  @HiveField(11)
  final double? longitude;

  @HiveField(12)
  final Map<String, dynamic>? environmentData; // temp, humidity at capture

  @HiveField(13)
  final bool isSynced;

  @HiveField(14)
  final String? syncError;

  @HiveField(15)
  final List<String>? appliedTreatments;

  @HiveField(16)
  final String? farmerNotes;

  @HiveField(17)
  final DateTime createdAt;

  @HiveField(18)
  final DateTime updatedAt;

  CropHealth({
    required this.id,
    required this.farmId,
    required this.userId,
    required this.cropName,
    required this.imageLocalPath,
    this.imageUrl,
    this.diagnosis,
    required this.status,
    required this.capturedAt,
    this.analyzedAt,
    this.latitude,
    this.longitude,
    this.environmentData,
    this.isSynced = false,
    this.syncError,
    this.appliedTreatments,
    this.farmerNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CropHealth.fromJson(Map<String, dynamic> json) {
    return CropHealth(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      userId: json['userId'] as String,
      cropName: json['cropName'] as String,
      imageLocalPath: json['imageLocalPath'] as String,
      imageUrl: json['imageUrl'] as String?,
      diagnosis:
          json['diagnosis'] != null
              ? DiagnosisResult.fromJson(
                json['diagnosis'] as Map<String, dynamic>,
              )
              : null,
      status: json['status'] as String,
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      analyzedAt:
          json['analyzedAt'] != null
              ? DateTime.parse(json['analyzedAt'] as String)
              : null,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      environmentData: json['environmentData'] as Map<String, dynamic>?,
      isSynced: json['isSynced'] as bool? ?? true,
      syncError: json['syncError'] as String?,
      appliedTreatments:
          json['appliedTreatments'] != null
              ? List<String>.from(json['appliedTreatments'] as List)
              : null,
      farmerNotes: json['farmerNotes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'userId': userId,
      'cropName': cropName,
      'imageLocalPath': imageLocalPath,
      'imageUrl': imageUrl,
      'diagnosis': diagnosis?.toJson(),
      'status': status,
      'capturedAt': capturedAt.toIso8601String(),
      'analyzedAt': analyzedAt?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'environmentData': environmentData,
      'isSynced': isSynced,
      'syncError': syncError,
      'appliedTreatments': appliedTreatments,
      'farmerNotes': farmerNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  CropHealth copyWith({
    String? id,
    String? farmId,
    String? userId,
    String? cropName,
    String? imageLocalPath,
    String? imageUrl,
    DiagnosisResult? diagnosis,
    String? status,
    DateTime? capturedAt,
    DateTime? analyzedAt,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? environmentData,
    bool? isSynced,
    String? syncError,
    List<String>? appliedTreatments,
    String? farmerNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CropHealth(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      userId: userId ?? this.userId,
      cropName: cropName ?? this.cropName,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      imageUrl: imageUrl ?? this.imageUrl,
      diagnosis: diagnosis ?? this.diagnosis,
      status: status ?? this.status,
      capturedAt: capturedAt ?? this.capturedAt,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      environmentData: environmentData ?? this.environmentData,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
      appliedTreatments: appliedTreatments ?? this.appliedTreatments,
      farmerNotes: farmerNotes ?? this.farmerNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isHealthy => diagnosis?.severity == 'none';
  bool get isPending => status == 'pending' || status == 'analyzing';
  bool get hasDiagnosis => diagnosis != null && status == 'completed';
}

/// Diagnosis Result from AI analysis
@HiveType(typeId: 100)
class DiagnosisResult {
  @HiveField(0)
  final String diseaseName;

  @HiveField(1)
  final String diseaseNameLocal; // In regional language

  @HiveField(2)
  final String category; // fungal, bacterial, viral, pest, nutrient_deficiency

  @HiveField(3)
  final String severity; // none, low, medium, high, critical

  @HiveField(4)
  final double confidence; // 0.0 to 1.0

  @HiveField(5)
  final String description;

  @HiveField(6)
  final String descriptionLocal;

  @HiveField(7)
  final List<String> symptoms;

  @HiveField(8)
  final List<String> symptomsLocal;

  @HiveField(9)
  final List<Treatment> treatments;

  @HiveField(10)
  final List<String> preventiveMeasures;

  @HiveField(11)
  final List<String> preventiveMeasuresLocal;

  @HiveField(12)
  final String? expertAdvice;

  @HiveField(13)
  final String? expertAdviceLocal;

  @HiveField(14)
  final double? estimatedYieldLoss; // Percentage

  @HiveField(15)
  final int? spreadRiskDays; // Days before it might spread

  @HiveField(16)
  final List<String>? affectedCrops; // Other crops at risk

  @HiveField(17)
  final String? weatherCorrelation;

  DiagnosisResult({
    required this.diseaseName,
    required this.diseaseNameLocal,
    required this.category,
    required this.severity,
    required this.confidence,
    required this.description,
    required this.descriptionLocal,
    required this.symptoms,
    required this.symptomsLocal,
    required this.treatments,
    required this.preventiveMeasures,
    required this.preventiveMeasuresLocal,
    this.expertAdvice,
    this.expertAdviceLocal,
    this.estimatedYieldLoss,
    this.spreadRiskDays,
    this.affectedCrops,
    this.weatherCorrelation,
  });

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    return DiagnosisResult(
      diseaseName: json['diseaseName'] as String,
      diseaseNameLocal: json['diseaseNameLocal'] as String,
      category: json['category'] as String,
      severity: json['severity'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      description: json['description'] as String,
      descriptionLocal: json['descriptionLocal'] as String,
      symptoms: List<String>.from(json['symptoms'] as List),
      symptomsLocal: List<String>.from(json['symptomsLocal'] as List),
      treatments:
          (json['treatments'] as List)
              .map((e) => Treatment.fromJson(e as Map<String, dynamic>))
              .toList(),
      preventiveMeasures: List<String>.from(json['preventiveMeasures'] as List),
      preventiveMeasuresLocal: List<String>.from(
        json['preventiveMeasuresLocal'] as List,
      ),
      expertAdvice: json['expertAdvice'] as String?,
      expertAdviceLocal: json['expertAdviceLocal'] as String?,
      estimatedYieldLoss: (json['estimatedYieldLoss'] as num?)?.toDouble(),
      spreadRiskDays: json['spreadRiskDays'] as int?,
      affectedCrops:
          json['affectedCrops'] != null
              ? List<String>.from(json['affectedCrops'] as List)
              : null,
      weatherCorrelation: json['weatherCorrelation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseName': diseaseName,
      'diseaseNameLocal': diseaseNameLocal,
      'category': category,
      'severity': severity,
      'confidence': confidence,
      'description': description,
      'descriptionLocal': descriptionLocal,
      'symptoms': symptoms,
      'symptomsLocal': symptomsLocal,
      'treatments': treatments.map((e) => e.toJson()).toList(),
      'preventiveMeasures': preventiveMeasures,
      'preventiveMeasuresLocal': preventiveMeasuresLocal,
      'expertAdvice': expertAdvice,
      'expertAdviceLocal': expertAdviceLocal,
      'estimatedYieldLoss': estimatedYieldLoss,
      'spreadRiskDays': spreadRiskDays,
      'affectedCrops': affectedCrops,
      'weatherCorrelation': weatherCorrelation,
    };
  }
}

/// Treatment recommendation
@HiveType(typeId: 101)
class Treatment {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String nameLocal;

  @HiveField(2)
  final String type; // chemical, organic, biological

  @HiveField(3)
  final String dosage;

  @HiveField(4)
  final String applicationMethod;

  @HiveField(5)
  final String applicationMethodLocal;

  @HiveField(6)
  final String frequency;

  @HiveField(7)
  final double? estimatedCost;

  @HiveField(8)
  final bool isOrganic;

  @HiveField(9)
  final List<String>? precautions;

  @HiveField(10)
  final String? alternativeName; // Generic alternative

  @HiveField(11)
  final int? waitingPeriodDays; // Before harvest

  Treatment({
    required this.name,
    required this.nameLocal,
    required this.type,
    required this.dosage,
    required this.applicationMethod,
    required this.applicationMethodLocal,
    required this.frequency,
    this.estimatedCost,
    this.isOrganic = false,
    this.precautions,
    this.alternativeName,
    this.waitingPeriodDays,
  });

  factory Treatment.fromJson(Map<String, dynamic> json) {
    return Treatment(
      name: json['name'] as String,
      nameLocal: json['nameLocal'] as String,
      type: json['type'] as String,
      dosage: json['dosage'] as String,
      applicationMethod: json['applicationMethod'] as String,
      applicationMethodLocal: json['applicationMethodLocal'] as String,
      frequency: json['frequency'] as String,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      isOrganic: json['isOrganic'] as bool? ?? false,
      precautions:
          json['precautions'] != null
              ? List<String>.from(json['precautions'] as List)
              : null,
      alternativeName: json['alternativeName'] as String?,
      waitingPeriodDays: json['waitingPeriodDays'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'nameLocal': nameLocal,
      'type': type,
      'dosage': dosage,
      'applicationMethod': applicationMethod,
      'applicationMethodLocal': applicationMethodLocal,
      'frequency': frequency,
      'estimatedCost': estimatedCost,
      'isOrganic': isOrganic,
      'precautions': precautions,
      'alternativeName': alternativeName,
      'waitingPeriodDays': waitingPeriodDays,
    };
  }
}
