// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advisor_alert.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AdvisorAlertAdapter extends TypeAdapter<AdvisorAlert> {
  @override
  final int typeId = 7;

  @override
  AdvisorAlert read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AdvisorAlert(
      id: fields[0] as String,
      farmId: fields[1] as String,
      userId: fields[2] as String,
      alertType: fields[3] as String,
      priority: fields[4] as String,
      title: fields[5] as String,
      titleLocal: fields[6] as String,
      message: fields[7] as String,
      messageLocal: fields[8] as String,
      actionRequired: fields[9] as String?,
      actionRequiredLocal: fields[10] as String?,
      cropName: fields[11] as String?,
      metadata: (fields[12] as Map?)?.cast<String, dynamic>(),
      scheduledFor: fields[13] as DateTime,
      completedAt: fields[14] as DateTime?,
      isRead: fields[15] as bool,
      isCompleted: fields[16] as bool,
      isDismissed: fields[17] as bool,
      createdAt: fields[18] as DateTime,
      expiresAt: fields[19] as DateTime,
      isSynced: fields[20] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AdvisorAlert obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmId)
      ..writeByte(2)
      ..write(obj.userId)
      ..writeByte(3)
      ..write(obj.alertType)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.title)
      ..writeByte(6)
      ..write(obj.titleLocal)
      ..writeByte(7)
      ..write(obj.message)
      ..writeByte(8)
      ..write(obj.messageLocal)
      ..writeByte(9)
      ..write(obj.actionRequired)
      ..writeByte(10)
      ..write(obj.actionRequiredLocal)
      ..writeByte(11)
      ..write(obj.cropName)
      ..writeByte(12)
      ..write(obj.metadata)
      ..writeByte(13)
      ..write(obj.scheduledFor)
      ..writeByte(14)
      ..write(obj.completedAt)
      ..writeByte(15)
      ..write(obj.isRead)
      ..writeByte(16)
      ..write(obj.isCompleted)
      ..writeByte(17)
      ..write(obj.isDismissed)
      ..writeByte(18)
      ..write(obj.createdAt)
      ..writeByte(19)
      ..write(obj.expiresAt)
      ..writeByte(20)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdvisorAlertAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WeatherDataAdapter extends TypeAdapter<WeatherData> {
  @override
  final int typeId = 5;

  @override
  WeatherData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WeatherData(
      id: fields[0] as String,
      farmId: fields[1] as String,
      temperature: fields[2] as double,
      humidity: fields[3] as double,
      rainfall: fields[4] as double?,
      windSpeed: fields[5] as double?,
      windDirection: fields[6] as String?,
      condition: fields[7] as String,
      conditionLocal: fields[8] as String?,
      iconCode: fields[9] as String?,
      forecastDate: fields[10] as DateTime,
      minTemp: fields[11] as double?,
      maxTemp: fields[12] as double?,
      soilMoisture: fields[13] as double?,
      farmingAdvice: fields[14] as String?,
      farmingAdviceLocal: fields[15] as String?,
      fetchedAt: fields[16] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WeatherData obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmId)
      ..writeByte(2)
      ..write(obj.temperature)
      ..writeByte(3)
      ..write(obj.humidity)
      ..writeByte(4)
      ..write(obj.rainfall)
      ..writeByte(5)
      ..write(obj.windSpeed)
      ..writeByte(6)
      ..write(obj.windDirection)
      ..writeByte(7)
      ..write(obj.condition)
      ..writeByte(8)
      ..write(obj.conditionLocal)
      ..writeByte(9)
      ..write(obj.iconCode)
      ..writeByte(10)
      ..write(obj.forecastDate)
      ..writeByte(11)
      ..write(obj.minTemp)
      ..writeByte(12)
      ..write(obj.maxTemp)
      ..writeByte(13)
      ..write(obj.soilMoisture)
      ..writeByte(14)
      ..write(obj.farmingAdvice)
      ..writeByte(15)
      ..write(obj.farmingAdviceLocal)
      ..writeByte(16)
      ..write(obj.fetchedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
