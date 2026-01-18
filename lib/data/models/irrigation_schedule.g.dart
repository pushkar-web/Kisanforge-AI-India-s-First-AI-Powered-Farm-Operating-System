// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'irrigation_schedule.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IrrigationScheduleAdapter extends TypeAdapter<IrrigationSchedule> {
  @override
  final int typeId = 24;

  @override
  IrrigationSchedule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IrrigationSchedule(
      id: fields[0] as String,
      farmId: fields[1] as String,
      plotId: fields[2] as String?,
      cropName: fields[3] as String,
      irrigationType: fields[4] as IrrigationType,
      scheduledTime: fields[5] as DateTime,
      durationMinutes: fields[6] as int,
      waterQuantityLiters: fields[7] as double?,
      status: fields[8] as IrrigationStatus,
      isRecurring: fields[9] as bool,
      recurrence: fields[10] as RecurrencePattern?,
      soilMoistureLevel: fields[11] as double?,
      isAiRecommended: fields[12] as bool,
      aiRecommendationReason: fields[13] as String?,
      completedAt: fields[14] as DateTime?,
      actualWaterUsed: fields[15] as double?,
      notes: fields[16] as String?,
      createdAt: fields[17] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, IrrigationSchedule obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmId)
      ..writeByte(2)
      ..write(obj.plotId)
      ..writeByte(3)
      ..write(obj.cropName)
      ..writeByte(4)
      ..write(obj.irrigationType)
      ..writeByte(5)
      ..write(obj.scheduledTime)
      ..writeByte(6)
      ..write(obj.durationMinutes)
      ..writeByte(7)
      ..write(obj.waterQuantityLiters)
      ..writeByte(8)
      ..write(obj.status)
      ..writeByte(9)
      ..write(obj.isRecurring)
      ..writeByte(10)
      ..write(obj.recurrence)
      ..writeByte(11)
      ..write(obj.soilMoistureLevel)
      ..writeByte(12)
      ..write(obj.isAiRecommended)
      ..writeByte(13)
      ..write(obj.aiRecommendationReason)
      ..writeByte(14)
      ..write(obj.completedAt)
      ..writeByte(15)
      ..write(obj.actualWaterUsed)
      ..writeByte(16)
      ..write(obj.notes)
      ..writeByte(17)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IrrigationScheduleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class IrrigationTypeAdapter extends TypeAdapter<IrrigationType> {
  @override
  final int typeId = 25;

  @override
  IrrigationType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return IrrigationType.drip;
      case 1:
        return IrrigationType.sprinkler;
      case 2:
        return IrrigationType.flood;
      case 3:
        return IrrigationType.furrow;
      case 4:
        return IrrigationType.manual;
      case 5:
        return IrrigationType.centerPivot;
      default:
        return IrrigationType.drip;
    }
  }

  @override
  void write(BinaryWriter writer, IrrigationType obj) {
    switch (obj) {
      case IrrigationType.drip:
        writer.writeByte(0);
        break;
      case IrrigationType.sprinkler:
        writer.writeByte(1);
        break;
      case IrrigationType.flood:
        writer.writeByte(2);
        break;
      case IrrigationType.furrow:
        writer.writeByte(3);
        break;
      case IrrigationType.manual:
        writer.writeByte(4);
        break;
      case IrrigationType.centerPivot:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IrrigationTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class IrrigationStatusAdapter extends TypeAdapter<IrrigationStatus> {
  @override
  final int typeId = 26;

  @override
  IrrigationStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return IrrigationStatus.scheduled;
      case 1:
        return IrrigationStatus.inProgress;
      case 2:
        return IrrigationStatus.completed;
      case 3:
        return IrrigationStatus.skipped;
      case 4:
        return IrrigationStatus.cancelled;
      default:
        return IrrigationStatus.scheduled;
    }
  }

  @override
  void write(BinaryWriter writer, IrrigationStatus obj) {
    switch (obj) {
      case IrrigationStatus.scheduled:
        writer.writeByte(0);
        break;
      case IrrigationStatus.inProgress:
        writer.writeByte(1);
        break;
      case IrrigationStatus.completed:
        writer.writeByte(2);
        break;
      case IrrigationStatus.skipped:
        writer.writeByte(3);
        break;
      case IrrigationStatus.cancelled:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IrrigationStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RecurrencePatternAdapter extends TypeAdapter<RecurrencePattern> {
  @override
  final int typeId = 27;

  @override
  RecurrencePattern read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RecurrencePattern.daily;
      case 1:
        return RecurrencePattern.everyOtherDay;
      case 2:
        return RecurrencePattern.twiceWeekly;
      case 3:
        return RecurrencePattern.weekly;
      case 4:
        return RecurrencePattern.biweekly;
      case 5:
        return RecurrencePattern.custom;
      default:
        return RecurrencePattern.daily;
    }
  }

  @override
  void write(BinaryWriter writer, RecurrencePattern obj) {
    switch (obj) {
      case RecurrencePattern.daily:
        writer.writeByte(0);
        break;
      case RecurrencePattern.everyOtherDay:
        writer.writeByte(1);
        break;
      case RecurrencePattern.twiceWeekly:
        writer.writeByte(2);
        break;
      case RecurrencePattern.weekly:
        writer.writeByte(3);
        break;
      case RecurrencePattern.biweekly:
        writer.writeByte(4);
        break;
      case RecurrencePattern.custom:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecurrencePatternAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
