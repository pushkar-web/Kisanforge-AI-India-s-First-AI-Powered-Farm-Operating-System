// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'farm.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FarmAdapter extends TypeAdapter<Farm> {
  @override
  final int typeId = 1;

  @override
  Farm read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Farm(
      id: fields[0] as String,
      userId: fields[1] as String,
      name: fields[2] as String,
      areaInAcres: fields[3] as double,
      soilType: fields[4] as String,
      irrigationType: fields[5] as String,
      location: fields[6] as GeoLocation,
      village: fields[7] as String?,
      taluka: fields[8] as String?,
      district: fields[9] as String,
      state: fields[10] as String,
      pincode: fields[11] as String?,
      currentCrops: (fields[12] as List).cast<String>(),
      primaryCrop: fields[13] as String?,
      previousCrops: (fields[14] as List?)?.cast<String>(),
      landOwnership: fields[15] as String?,
      surveyNumber: fields[16] as String?,
      imageUrls: (fields[17] as List?)?.cast<String>(),
      soilTestResults: (fields[18] as Map?)?.cast<String, dynamic>(),
      waterSource: (fields[19] as Map?)?.cast<String, dynamic>(),
      hasSensor: fields[20] as bool,
      sensorDeviceId: fields[21] as String?,
      createdAt: fields[22] as DateTime,
      updatedAt: fields[23] as DateTime,
      isSynced: fields[24] as bool,
      syncError: fields[25] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Farm obj) {
    writer
      ..writeByte(26)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.areaInAcres)
      ..writeByte(4)
      ..write(obj.soilType)
      ..writeByte(5)
      ..write(obj.irrigationType)
      ..writeByte(6)
      ..write(obj.location)
      ..writeByte(7)
      ..write(obj.village)
      ..writeByte(8)
      ..write(obj.taluka)
      ..writeByte(9)
      ..write(obj.district)
      ..writeByte(10)
      ..write(obj.state)
      ..writeByte(11)
      ..write(obj.pincode)
      ..writeByte(12)
      ..write(obj.currentCrops)
      ..writeByte(13)
      ..write(obj.primaryCrop)
      ..writeByte(14)
      ..write(obj.previousCrops)
      ..writeByte(15)
      ..write(obj.landOwnership)
      ..writeByte(16)
      ..write(obj.surveyNumber)
      ..writeByte(17)
      ..write(obj.imageUrls)
      ..writeByte(18)
      ..write(obj.soilTestResults)
      ..writeByte(19)
      ..write(obj.waterSource)
      ..writeByte(20)
      ..write(obj.hasSensor)
      ..writeByte(21)
      ..write(obj.sensorDeviceId)
      ..writeByte(22)
      ..write(obj.createdAt)
      ..writeByte(23)
      ..write(obj.updatedAt)
      ..writeByte(24)
      ..write(obj.isSynced)
      ..writeByte(25)
      ..write(obj.syncError);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FarmAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
