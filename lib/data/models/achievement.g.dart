// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'achievement.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AchievementAdapter extends TypeAdapter<Achievement> {
  @override
  final int typeId = 28;

  @override
  Achievement read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Achievement(
      id: fields[0] as String,
      title: fields[1] as String,
      titleLocal: fields[2] as String,
      description: fields[3] as String,
      descriptionLocal: fields[4] as String,
      icon: fields[5] as String,
      category: fields[6] as AchievementCategory,
      tier: fields[7] as AchievementTier,
      pointsValue: fields[8] as int,
      targetValue: fields[9] as int,
      currentProgress: fields[10] as int,
      isUnlocked: fields[11] as bool,
      unlockedAt: fields[12] as DateTime?,
      isHidden: fields[13] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Achievement obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.titleLocal)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.descriptionLocal)
      ..writeByte(5)
      ..write(obj.icon)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.tier)
      ..writeByte(8)
      ..write(obj.pointsValue)
      ..writeByte(9)
      ..write(obj.targetValue)
      ..writeByte(10)
      ..write(obj.currentProgress)
      ..writeByte(11)
      ..write(obj.isUnlocked)
      ..writeByte(12)
      ..write(obj.unlockedAt)
      ..writeByte(13)
      ..write(obj.isHidden);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AchievementAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FarmerLevelAdapter extends TypeAdapter<FarmerLevel> {
  @override
  final int typeId = 31;

  @override
  FarmerLevel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FarmerLevel(
      level: fields[0] as int,
      title: fields[1] as String,
      titleLocal: fields[2] as String,
      currentXP: fields[3] as int,
      xpToNextLevel: fields[4] as int,
      totalAchievements: fields[5] as int,
      unlockedAchievements: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, FarmerLevel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.level)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.titleLocal)
      ..writeByte(3)
      ..write(obj.currentXP)
      ..writeByte(4)
      ..write(obj.xpToNextLevel)
      ..writeByte(5)
      ..write(obj.totalAchievements)
      ..writeByte(6)
      ..write(obj.unlockedAchievements);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FarmerLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AchievementCategoryAdapter extends TypeAdapter<AchievementCategory> {
  @override
  final int typeId = 29;

  @override
  AchievementCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AchievementCategory.cropDoctor;
      case 1:
        return AchievementCategory.market;
      case 2:
        return AchievementCategory.community;
      case 3:
        return AchievementCategory.learning;
      case 4:
        return AchievementCategory.sustainability;
      case 5:
        return AchievementCategory.consistency;
      case 6:
        return AchievementCategory.innovation;
      case 7:
        return AchievementCategory.special;
      default:
        return AchievementCategory.cropDoctor;
    }
  }

  @override
  void write(BinaryWriter writer, AchievementCategory obj) {
    switch (obj) {
      case AchievementCategory.cropDoctor:
        writer.writeByte(0);
        break;
      case AchievementCategory.market:
        writer.writeByte(1);
        break;
      case AchievementCategory.community:
        writer.writeByte(2);
        break;
      case AchievementCategory.learning:
        writer.writeByte(3);
        break;
      case AchievementCategory.sustainability:
        writer.writeByte(4);
        break;
      case AchievementCategory.consistency:
        writer.writeByte(5);
        break;
      case AchievementCategory.innovation:
        writer.writeByte(6);
        break;
      case AchievementCategory.special:
        writer.writeByte(7);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AchievementCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AchievementTierAdapter extends TypeAdapter<AchievementTier> {
  @override
  final int typeId = 30;

  @override
  AchievementTier read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AchievementTier.bronze;
      case 1:
        return AchievementTier.silver;
      case 2:
        return AchievementTier.gold;
      case 3:
        return AchievementTier.platinum;
      case 4:
        return AchievementTier.diamond;
      default:
        return AchievementTier.bronze;
    }
  }

  @override
  void write(BinaryWriter writer, AchievementTier obj) {
    switch (obj) {
      case AchievementTier.bronze:
        writer.writeByte(0);
        break;
      case AchievementTier.silver:
        writer.writeByte(1);
        break;
      case AchievementTier.gold:
        writer.writeByte(2);
        break;
      case AchievementTier.platinum:
        writer.writeByte(3);
        break;
      case AchievementTier.diamond:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AchievementTierAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
