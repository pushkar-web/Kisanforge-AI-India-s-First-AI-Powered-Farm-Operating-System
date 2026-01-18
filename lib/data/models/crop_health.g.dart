// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crop_health.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CropHealthAdapter extends TypeAdapter<CropHealth> {
  @override
  final int typeId = 2;

  @override
  CropHealth read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CropHealth(
      id: fields[0] as String,
      farmId: fields[1] as String,
      userId: fields[2] as String,
      cropName: fields[3] as String,
      imageLocalPath: fields[4] as String,
      imageUrl: fields[5] as String?,
      diagnosis: fields[6] as DiagnosisResult?,
      status: fields[7] as String,
      capturedAt: fields[8] as DateTime,
      analyzedAt: fields[9] as DateTime?,
      latitude: fields[10] as double?,
      longitude: fields[11] as double?,
      environmentData: (fields[12] as Map?)?.cast<String, dynamic>(),
      isSynced: fields[13] as bool,
      syncError: fields[14] as String?,
      appliedTreatments: (fields[15] as List?)?.cast<String>(),
      farmerNotes: fields[16] as String?,
      createdAt: fields[17] as DateTime,
      updatedAt: fields[18] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CropHealth obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmId)
      ..writeByte(2)
      ..write(obj.userId)
      ..writeByte(3)
      ..write(obj.cropName)
      ..writeByte(4)
      ..write(obj.imageLocalPath)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.diagnosis)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.capturedAt)
      ..writeByte(9)
      ..write(obj.analyzedAt)
      ..writeByte(10)
      ..write(obj.latitude)
      ..writeByte(11)
      ..write(obj.longitude)
      ..writeByte(12)
      ..write(obj.environmentData)
      ..writeByte(13)
      ..write(obj.isSynced)
      ..writeByte(14)
      ..write(obj.syncError)
      ..writeByte(15)
      ..write(obj.appliedTreatments)
      ..writeByte(16)
      ..write(obj.farmerNotes)
      ..writeByte(17)
      ..write(obj.createdAt)
      ..writeByte(18)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CropHealthAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DiagnosisResultAdapter extends TypeAdapter<DiagnosisResult> {
  @override
  final int typeId = 100;

  @override
  DiagnosisResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DiagnosisResult(
      diseaseName: fields[0] as String,
      diseaseNameLocal: fields[1] as String,
      category: fields[2] as String,
      severity: fields[3] as String,
      confidence: fields[4] as double,
      description: fields[5] as String,
      descriptionLocal: fields[6] as String,
      symptoms: (fields[7] as List).cast<String>(),
      symptomsLocal: (fields[8] as List).cast<String>(),
      treatments: (fields[9] as List).cast<Treatment>(),
      preventiveMeasures: (fields[10] as List).cast<String>(),
      preventiveMeasuresLocal: (fields[11] as List).cast<String>(),
      expertAdvice: fields[12] as String?,
      expertAdviceLocal: fields[13] as String?,
      estimatedYieldLoss: fields[14] as double?,
      spreadRiskDays: fields[15] as int?,
      affectedCrops: (fields[16] as List?)?.cast<String>(),
      weatherCorrelation: fields[17] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DiagnosisResult obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.diseaseName)
      ..writeByte(1)
      ..write(obj.diseaseNameLocal)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.severity)
      ..writeByte(4)
      ..write(obj.confidence)
      ..writeByte(5)
      ..write(obj.description)
      ..writeByte(6)
      ..write(obj.descriptionLocal)
      ..writeByte(7)
      ..write(obj.symptoms)
      ..writeByte(8)
      ..write(obj.symptomsLocal)
      ..writeByte(9)
      ..write(obj.treatments)
      ..writeByte(10)
      ..write(obj.preventiveMeasures)
      ..writeByte(11)
      ..write(obj.preventiveMeasuresLocal)
      ..writeByte(12)
      ..write(obj.expertAdvice)
      ..writeByte(13)
      ..write(obj.expertAdviceLocal)
      ..writeByte(14)
      ..write(obj.estimatedYieldLoss)
      ..writeByte(15)
      ..write(obj.spreadRiskDays)
      ..writeByte(16)
      ..write(obj.affectedCrops)
      ..writeByte(17)
      ..write(obj.weatherCorrelation);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiagnosisResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TreatmentAdapter extends TypeAdapter<Treatment> {
  @override
  final int typeId = 101;

  @override
  Treatment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Treatment(
      name: fields[0] as String,
      nameLocal: fields[1] as String,
      type: fields[2] as String,
      dosage: fields[3] as String,
      applicationMethod: fields[4] as String,
      applicationMethodLocal: fields[5] as String,
      frequency: fields[6] as String,
      estimatedCost: fields[7] as double?,
      isOrganic: fields[8] as bool,
      precautions: (fields[9] as List?)?.cast<String>(),
      alternativeName: fields[10] as String?,
      waitingPeriodDays: fields[11] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Treatment obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.nameLocal)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.dosage)
      ..writeByte(4)
      ..write(obj.applicationMethod)
      ..writeByte(5)
      ..write(obj.applicationMethodLocal)
      ..writeByte(6)
      ..write(obj.frequency)
      ..writeByte(7)
      ..write(obj.estimatedCost)
      ..writeByte(8)
      ..write(obj.isOrganic)
      ..writeByte(9)
      ..write(obj.precautions)
      ..writeByte(10)
      ..write(obj.alternativeName)
      ..writeByte(11)
      ..write(obj.waitingPeriodDays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TreatmentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
