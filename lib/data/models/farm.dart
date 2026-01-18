/// KisanForge AI - Farm Model
/// Core farm entity with Hive support for offline storage

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import 'geo_location.dart';

part 'farm.g.dart';

@HiveType(typeId: HiveTypeIds.farm)
class Farm extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final double areaInAcres;

  @HiveField(4)
  final String soilType;

  @HiveField(5)
  final String irrigationType;

  @HiveField(6)
  final GeoLocation location;

  @HiveField(7)
  final String? village;

  @HiveField(8)
  final String? taluka;

  @HiveField(9)
  final String district;

  @HiveField(10)
  final String state;

  @HiveField(11)
  final String? pincode;

  @HiveField(12)
  final List<String> currentCrops;

  @HiveField(13)
  final String? primaryCrop;

  @HiveField(14)
  final List<String>? previousCrops;

  @HiveField(15)
  final String? landOwnership; // owned, leased, shared

  @HiveField(16)
  final String? surveyNumber;

  @HiveField(17)
  final List<String>? imageUrls;

  @HiveField(18)
  final Map<String, dynamic>? soilTestResults;

  @HiveField(19)
  final Map<String, dynamic>? waterSource;

  @HiveField(20)
  final bool hasSensor;

  @HiveField(21)
  final String? sensorDeviceId;

  @HiveField(22)
  final DateTime createdAt;

  @HiveField(23)
  final DateTime updatedAt;

  @HiveField(24)
  final bool isSynced;

  @HiveField(25)
  final String? syncError;

  Farm({
    required this.id,
    required this.userId,
    required this.name,
    required this.areaInAcres,
    required this.soilType,
    required this.irrigationType,
    required this.location,
    this.village,
    this.taluka,
    required this.district,
    required this.state,
    this.pincode,
    required this.currentCrops,
    this.primaryCrop,
    this.previousCrops,
    this.landOwnership,
    this.surveyNumber,
    this.imageUrls,
    this.soilTestResults,
    this.waterSource,
    this.hasSensor = false,
    this.sensorDeviceId,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.syncError,
  });

  /// Create farm from JSON
  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      areaInAcres: (json['areaInAcres'] as num).toDouble(),
      soilType: json['soilType'] as String,
      irrigationType: json['irrigationType'] as String,
      location: GeoLocation.fromJson(json['location'] as Map<String, dynamic>),
      village: json['village'] as String?,
      taluka: json['taluka'] as String?,
      district: json['district'] as String,
      state: json['state'] as String,
      pincode: json['pincode'] as String?,
      currentCrops: List<String>.from(json['currentCrops'] as List),
      primaryCrop: json['primaryCrop'] as String?,
      previousCrops:
          json['previousCrops'] != null
              ? List<String>.from(json['previousCrops'] as List)
              : null,
      landOwnership: json['landOwnership'] as String?,
      surveyNumber: json['surveyNumber'] as String?,
      imageUrls:
          json['imageUrls'] != null
              ? List<String>.from(json['imageUrls'] as List)
              : null,
      soilTestResults: json['soilTestResults'] as Map<String, dynamic>?,
      waterSource: json['waterSource'] as Map<String, dynamic>?,
      hasSensor: json['hasSensor'] as bool? ?? false,
      sensorDeviceId: json['sensorDeviceId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSynced: json['isSynced'] as bool? ?? true,
      syncError: json['syncError'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'areaInAcres': areaInAcres,
      'soilType': soilType,
      'irrigationType': irrigationType,
      'location': location.toJson(),
      'village': village,
      'taluka': taluka,
      'district': district,
      'state': state,
      'pincode': pincode,
      'currentCrops': currentCrops,
      'primaryCrop': primaryCrop,
      'previousCrops': previousCrops,
      'landOwnership': landOwnership,
      'surveyNumber': surveyNumber,
      'imageUrls': imageUrls,
      'soilTestResults': soilTestResults,
      'waterSource': waterSource,
      'hasSensor': hasSensor,
      'sensorDeviceId': sensorDeviceId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
      'syncError': syncError,
    };
  }

  /// Copy with method
  Farm copyWith({
    String? id,
    String? userId,
    String? name,
    double? areaInAcres,
    String? soilType,
    String? irrigationType,
    GeoLocation? location,
    String? village,
    String? taluka,
    String? district,
    String? state,
    String? pincode,
    List<String>? currentCrops,
    String? primaryCrop,
    List<String>? previousCrops,
    String? landOwnership,
    String? surveyNumber,
    List<String>? imageUrls,
    Map<String, dynamic>? soilTestResults,
    Map<String, dynamic>? waterSource,
    bool? hasSensor,
    String? sensorDeviceId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    String? syncError,
  }) {
    return Farm(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      areaInAcres: areaInAcres ?? this.areaInAcres,
      soilType: soilType ?? this.soilType,
      irrigationType: irrigationType ?? this.irrigationType,
      location: location ?? this.location,
      village: village ?? this.village,
      taluka: taluka ?? this.taluka,
      district: district ?? this.district,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      currentCrops: currentCrops ?? this.currentCrops,
      primaryCrop: primaryCrop ?? this.primaryCrop,
      previousCrops: previousCrops ?? this.previousCrops,
      landOwnership: landOwnership ?? this.landOwnership,
      surveyNumber: surveyNumber ?? this.surveyNumber,
      imageUrls: imageUrls ?? this.imageUrls,
      soilTestResults: soilTestResults ?? this.soilTestResults,
      waterSource: waterSource ?? this.waterSource,
      hasSensor: hasSensor ?? this.hasSensor,
      sensorDeviceId: sensorDeviceId ?? this.sensorDeviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
    );
  }

  @override
  String toString() {
    return 'Farm(id: $id, name: $name, area: $areaInAcres acres, crops: $currentCrops)';
  }
}
