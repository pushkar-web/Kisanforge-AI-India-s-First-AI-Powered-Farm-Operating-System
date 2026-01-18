// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crop_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CropEventAdapter extends TypeAdapter<CropEvent> {
  @override
  final int typeId = 16;

  @override
  CropEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CropEvent(
      id: fields[0] as String,
      farmId: fields[1] as String,
      plotId: fields[2] as String?,
      cropName: fields[3] as String,
      eventType: fields[4] as CropEventType,
      title: fields[5] as String,
      description: fields[6] as String?,
      scheduledDate: fields[7] as DateTime,
      completedDate: fields[8] as DateTime?,
      status: fields[9] as CropEventStatus,
      priority: fields[10] as CropEventPriority,
      reminders: (fields[11] as List).cast<String>(),
      notes: fields[12] as String?,
      isAiGenerated: fields[13] as bool,
      estimatedCost: fields[14] as double?,
      actualCost: fields[15] as double?,
      createdAt: fields[16] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CropEvent obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmId)
      ..writeByte(2)
      ..write(obj.plotId)
      ..writeByte(3)
      ..write(obj.cropName)
      ..writeByte(4)
      ..write(obj.eventType)
      ..writeByte(5)
      ..write(obj.title)
      ..writeByte(6)
      ..write(obj.description)
      ..writeByte(7)
      ..write(obj.scheduledDate)
      ..writeByte(8)
      ..write(obj.completedDate)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.priority)
      ..writeByte(11)
      ..write(obj.reminders)
      ..writeByte(12)
      ..write(obj.notes)
      ..writeByte(13)
      ..write(obj.isAiGenerated)
      ..writeByte(14)
      ..write(obj.estimatedCost)
      ..writeByte(15)
      ..write(obj.actualCost)
      ..writeByte(16)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CropEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CropEventTypeAdapter extends TypeAdapter<CropEventType> {
  @override
  final int typeId = 17;

  @override
  CropEventType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CropEventType.soilPreparation;
      case 1:
        return CropEventType.sowing;
      case 2:
        return CropEventType.transplanting;
      case 3:
        return CropEventType.irrigation;
      case 4:
        return CropEventType.fertilizing;
      case 5:
        return CropEventType.pesticide;
      case 6:
        return CropEventType.weeding;
      case 7:
        return CropEventType.pruning;
      case 8:
        return CropEventType.harvesting;
      case 9:
        return CropEventType.soilTesting;
      case 10:
        return CropEventType.inspection;
      case 11:
        return CropEventType.other;
      default:
        return CropEventType.soilPreparation;
    }
  }

  @override
  void write(BinaryWriter writer, CropEventType obj) {
    switch (obj) {
      case CropEventType.soilPreparation:
        writer.writeByte(0);
        break;
      case CropEventType.sowing:
        writer.writeByte(1);
        break;
      case CropEventType.transplanting:
        writer.writeByte(2);
        break;
      case CropEventType.irrigation:
        writer.writeByte(3);
        break;
      case CropEventType.fertilizing:
        writer.writeByte(4);
        break;
      case CropEventType.pesticide:
        writer.writeByte(5);
        break;
      case CropEventType.weeding:
        writer.writeByte(6);
        break;
      case CropEventType.pruning:
        writer.writeByte(7);
        break;
      case CropEventType.harvesting:
        writer.writeByte(8);
        break;
      case CropEventType.soilTesting:
        writer.writeByte(9);
        break;
      case CropEventType.inspection:
        writer.writeByte(10);
        break;
      case CropEventType.other:
        writer.writeByte(11);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CropEventTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CropEventStatusAdapter extends TypeAdapter<CropEventStatus> {
  @override
  final int typeId = 18;

  @override
  CropEventStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CropEventStatus.pending;
      case 1:
        return CropEventStatus.inProgress;
      case 2:
        return CropEventStatus.completed;
      case 3:
        return CropEventStatus.skipped;
      case 4:
        return CropEventStatus.overdue;
      default:
        return CropEventStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, CropEventStatus obj) {
    switch (obj) {
      case CropEventStatus.pending:
        writer.writeByte(0);
        break;
      case CropEventStatus.inProgress:
        writer.writeByte(1);
        break;
      case CropEventStatus.completed:
        writer.writeByte(2);
        break;
      case CropEventStatus.skipped:
        writer.writeByte(3);
        break;
      case CropEventStatus.overdue:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CropEventStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CropEventPriorityAdapter extends TypeAdapter<CropEventPriority> {
  @override
  final int typeId = 19;

  @override
  CropEventPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CropEventPriority.low;
      case 1:
        return CropEventPriority.medium;
      case 2:
        return CropEventPriority.high;
      case 3:
        return CropEventPriority.critical;
      default:
        return CropEventPriority.low;
    }
  }

  @override
  void write(BinaryWriter writer, CropEventPriority obj) {
    switch (obj) {
      case CropEventPriority.low:
        writer.writeByte(0);
        break;
      case CropEventPriority.medium:
        writer.writeByte(1);
        break;
      case CropEventPriority.high:
        writer.writeByte(2);
        break;
      case CropEventPriority.critical:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CropEventPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
