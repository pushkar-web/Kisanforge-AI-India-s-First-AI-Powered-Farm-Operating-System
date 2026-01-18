// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InventoryItemAdapter extends TypeAdapter<InventoryItem> {
  @override
  final int typeId = 21;

  @override
  InventoryItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InventoryItem(
      id: fields[0] as String,
      farmId: fields[1] as String,
      name: fields[2] as String,
      nameLocal: fields[3] as String,
      category: fields[4] as InventoryCategory,
      quantity: fields[5] as double,
      unit: fields[6] as String,
      minStockLevel: fields[7] as double?,
      purchasePrice: fields[8] as double,
      purchaseDate: fields[9] as DateTime,
      expiryDate: fields[10] as DateTime?,
      supplier: fields[11] as String?,
      batchNumber: fields[12] as String?,
      notes: fields[13] as String?,
      imageUrl: fields[14] as String?,
      createdAt: fields[15] as DateTime,
      updatedAt: fields[16] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, InventoryItem obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.nameLocal)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.quantity)
      ..writeByte(6)
      ..write(obj.unit)
      ..writeByte(7)
      ..write(obj.minStockLevel)
      ..writeByte(8)
      ..write(obj.purchasePrice)
      ..writeByte(9)
      ..write(obj.purchaseDate)
      ..writeByte(10)
      ..write(obj.expiryDate)
      ..writeByte(11)
      ..write(obj.supplier)
      ..writeByte(12)
      ..write(obj.batchNumber)
      ..writeByte(13)
      ..write(obj.notes)
      ..writeByte(14)
      ..write(obj.imageUrl)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class InventoryUsageAdapter extends TypeAdapter<InventoryUsage> {
  @override
  final int typeId = 23;

  @override
  InventoryUsage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InventoryUsage(
      id: fields[0] as String,
      itemId: fields[1] as String,
      quantityUsed: fields[2] as double,
      plotId: fields[3] as String?,
      purpose: fields[4] as String,
      usedAt: fields[5] as DateTime,
      notes: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, InventoryUsage obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.itemId)
      ..writeByte(2)
      ..write(obj.quantityUsed)
      ..writeByte(3)
      ..write(obj.plotId)
      ..writeByte(4)
      ..write(obj.purpose)
      ..writeByte(5)
      ..write(obj.usedAt)
      ..writeByte(6)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryUsageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class InventoryCategoryAdapter extends TypeAdapter<InventoryCategory> {
  @override
  final int typeId = 22;

  @override
  InventoryCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return InventoryCategory.seeds;
      case 1:
        return InventoryCategory.fertilizer;
      case 2:
        return InventoryCategory.pesticide;
      case 3:
        return InventoryCategory.herbicide;
      case 4:
        return InventoryCategory.fungicide;
      case 5:
        return InventoryCategory.tools;
      case 6:
        return InventoryCategory.equipment;
      case 7:
        return InventoryCategory.fuel;
      case 8:
        return InventoryCategory.packaging;
      case 9:
        return InventoryCategory.other;
      default:
        return InventoryCategory.seeds;
    }
  }

  @override
  void write(BinaryWriter writer, InventoryCategory obj) {
    switch (obj) {
      case InventoryCategory.seeds:
        writer.writeByte(0);
        break;
      case InventoryCategory.fertilizer:
        writer.writeByte(1);
        break;
      case InventoryCategory.pesticide:
        writer.writeByte(2);
        break;
      case InventoryCategory.herbicide:
        writer.writeByte(3);
        break;
      case InventoryCategory.fungicide:
        writer.writeByte(4);
        break;
      case InventoryCategory.tools:
        writer.writeByte(5);
        break;
      case InventoryCategory.equipment:
        writer.writeByte(6);
        break;
      case InventoryCategory.fuel:
        writer.writeByte(7);
        break;
      case InventoryCategory.packaging:
        writer.writeByte(8);
        break;
      case InventoryCategory.other:
        writer.writeByte(9);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
