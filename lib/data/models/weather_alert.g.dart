// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_alert.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WeatherAlertAdapter extends TypeAdapter<WeatherAlert> {
  @override
  final int typeId = 12;

  @override
  WeatherAlert read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WeatherAlert(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      severity: fields[3] as WeatherSeverity,
      alertType: fields[4] as WeatherAlertType,
      startTime: fields[5] as DateTime,
      endTime: fields[6] as DateTime,
      affectedArea: fields[7] as String?,
      recommendations: (fields[8] as List).cast<String>(),
      isRead: fields[9] as bool,
      createdAt: fields[10] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WeatherAlert obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.severity)
      ..writeByte(4)
      ..write(obj.alertType)
      ..writeByte(5)
      ..write(obj.startTime)
      ..writeByte(6)
      ..write(obj.endTime)
      ..writeByte(7)
      ..write(obj.affectedArea)
      ..writeByte(8)
      ..write(obj.recommendations)
      ..writeByte(9)
      ..write(obj.isRead)
      ..writeByte(10)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherAlertAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WeatherForecastAdapter extends TypeAdapter<WeatherForecast> {
  @override
  final int typeId = 15;

  @override
  WeatherForecast read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WeatherForecast(
      date: fields[0] as DateTime,
      tempMin: fields[1] as double,
      tempMax: fields[2] as double,
      humidity: fields[3] as double,
      windSpeed: fields[4] as double,
      condition: fields[5] as String,
      icon: fields[6] as String,
      rainProbability: fields[7] as double,
      rainfall: fields[8] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, WeatherForecast obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.tempMin)
      ..writeByte(2)
      ..write(obj.tempMax)
      ..writeByte(3)
      ..write(obj.humidity)
      ..writeByte(4)
      ..write(obj.windSpeed)
      ..writeByte(5)
      ..write(obj.condition)
      ..writeByte(6)
      ..write(obj.icon)
      ..writeByte(7)
      ..write(obj.rainProbability)
      ..writeByte(8)
      ..write(obj.rainfall);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherForecastAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WeatherSeverityAdapter extends TypeAdapter<WeatherSeverity> {
  @override
  final int typeId = 13;

  @override
  WeatherSeverity read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return WeatherSeverity.normal;
      case 1:
        return WeatherSeverity.advisory;
      case 2:
        return WeatherSeverity.watch;
      case 3:
        return WeatherSeverity.warning;
      case 4:
        return WeatherSeverity.severe;
      case 5:
        return WeatherSeverity.extreme;
      default:
        return WeatherSeverity.normal;
    }
  }

  @override
  void write(BinaryWriter writer, WeatherSeverity obj) {
    switch (obj) {
      case WeatherSeverity.normal:
        writer.writeByte(0);
        break;
      case WeatherSeverity.advisory:
        writer.writeByte(1);
        break;
      case WeatherSeverity.watch:
        writer.writeByte(2);
        break;
      case WeatherSeverity.warning:
        writer.writeByte(3);
        break;
      case WeatherSeverity.severe:
        writer.writeByte(4);
        break;
      case WeatherSeverity.extreme:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherSeverityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WeatherAlertTypeAdapter extends TypeAdapter<WeatherAlertType> {
  @override
  final int typeId = 14;

  @override
  WeatherAlertType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return WeatherAlertType.rain;
      case 1:
        return WeatherAlertType.storm;
      case 2:
        return WeatherAlertType.heatwave;
      case 3:
        return WeatherAlertType.coldwave;
      case 4:
        return WeatherAlertType.frost;
      case 5:
        return WeatherAlertType.hail;
      case 6:
        return WeatherAlertType.flood;
      case 7:
        return WeatherAlertType.drought;
      case 8:
        return WeatherAlertType.wind;
      case 9:
        return WeatherAlertType.fog;
      default:
        return WeatherAlertType.rain;
    }
  }

  @override
  void write(BinaryWriter writer, WeatherAlertType obj) {
    switch (obj) {
      case WeatherAlertType.rain:
        writer.writeByte(0);
        break;
      case WeatherAlertType.storm:
        writer.writeByte(1);
        break;
      case WeatherAlertType.heatwave:
        writer.writeByte(2);
        break;
      case WeatherAlertType.coldwave:
        writer.writeByte(3);
        break;
      case WeatherAlertType.frost:
        writer.writeByte(4);
        break;
      case WeatherAlertType.hail:
        writer.writeByte(5);
        break;
      case WeatherAlertType.flood:
        writer.writeByte(6);
        break;
      case WeatherAlertType.drought:
        writer.writeByte(7);
        break;
      case WeatherAlertType.wind:
        writer.writeByte(8);
        break;
      case WeatherAlertType.fog:
        writer.writeByte(9);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherAlertTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
