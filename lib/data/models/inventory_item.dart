/// KisanForge AI - Inventory Item Model
/// Data model for farm inventory management

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'inventory_item.g.dart';

@HiveType(typeId: 21)
class InventoryItem extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmId;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String nameLocal;

  @HiveField(4)
  final InventoryCategory category;

  @HiveField(5)
  final double quantity;

  @HiveField(6)
  final String unit;

  @HiveField(7)
  final double? minStockLevel;

  @HiveField(8)
  final double purchasePrice;

  @HiveField(9)
  final DateTime purchaseDate;

  @HiveField(10)
  final DateTime? expiryDate;

  @HiveField(11)
  final String? supplier;

  @HiveField(12)
  final String? batchNumber;

  @HiveField(13)
  final String? notes;

  @HiveField(14)
  final String? imageUrl;

  @HiveField(15)
  final DateTime createdAt;

  @HiveField(16)
  final DateTime? updatedAt;

  const InventoryItem({
    required this.id,
    required this.farmId,
    required this.name,
    required this.nameLocal,
    required this.category,
    required this.quantity,
    required this.unit,
    this.minStockLevel,
    required this.purchasePrice,
    required this.purchaseDate,
    this.expiryDate,
    this.supplier,
    this.batchNumber,
    this.notes,
    this.imageUrl,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isLowStock =>
      minStockLevel != null && quantity <= minStockLevel!;

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isExpiringSoon =>
      expiryDate != null &&
      expiryDate!.isAfter(DateTime.now()) &&
      expiryDate!.isBefore(DateTime.now().add(const Duration(days: 30)));

  double get totalValue => quantity * purchasePrice;

  InventoryItem copyWith({
    String? id,
    String? farmId,
    String? name,
    String? nameLocal,
    InventoryCategory? category,
    double? quantity,
    String? unit,
    double? minStockLevel,
    double? purchasePrice,
    DateTime? purchaseDate,
    DateTime? expiryDate,
    String? supplier,
    String? batchNumber,
    String? notes,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      name: name ?? this.name,
      nameLocal: nameLocal ?? this.nameLocal,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expiryDate: expiryDate ?? this.expiryDate,
      supplier: supplier ?? this.supplier,
      batchNumber: batchNumber ?? this.batchNumber,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'name': name,
      'nameLocal': nameLocal,
      'category': category.index,
      'quantity': quantity,
      'unit': unit,
      'minStockLevel': minStockLevel,
      'purchasePrice': purchasePrice,
      'purchaseDate': purchaseDate.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'supplier': supplier,
      'batchNumber': batchNumber,
      'notes': notes,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      name: json['name'] as String,
      nameLocal: json['nameLocal'] as String? ?? json['name'] as String,
      category: InventoryCategory.values[json['category'] as int],
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      minStockLevel: (json['minStockLevel'] as num?)?.toDouble(),
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'] as String)
          : null,
      supplier: json['supplier'] as String?,
      batchNumber: json['batchNumber'] as String?,
      notes: json['notes'] as String?,
      imageUrl: json['imageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        farmId,
        name,
        nameLocal,
        category,
        quantity,
        unit,
        minStockLevel,
        purchasePrice,
        purchaseDate,
        expiryDate,
        supplier,
        batchNumber,
        notes,
        imageUrl,
        createdAt,
        updatedAt,
      ];
}

@HiveType(typeId: 22)
enum InventoryCategory {
  @HiveField(0)
  seeds,
  @HiveField(1)
  fertilizer,
  @HiveField(2)
  pesticide,
  @HiveField(3)
  herbicide,
  @HiveField(4)
  fungicide,
  @HiveField(5)
  tools,
  @HiveField(6)
  equipment,
  @HiveField(7)
  fuel,
  @HiveField(8)
  packaging,
  @HiveField(9)
  other,
}

extension InventoryCategoryExtension on InventoryCategory {
  String get displayName {
    switch (this) {
      case InventoryCategory.seeds:
        return 'Seeds';
      case InventoryCategory.fertilizer:
        return 'Fertilizers';
      case InventoryCategory.pesticide:
        return 'Pesticides';
      case InventoryCategory.herbicide:
        return 'Herbicides';
      case InventoryCategory.fungicide:
        return 'Fungicides';
      case InventoryCategory.tools:
        return 'Tools';
      case InventoryCategory.equipment:
        return 'Equipment';
      case InventoryCategory.fuel:
        return 'Fuel';
      case InventoryCategory.packaging:
        return 'Packaging';
      case InventoryCategory.other:
        return 'Other';
    }
  }

  String get localName {
    switch (this) {
      case InventoryCategory.seeds:
        return 'बियाणे';
      case InventoryCategory.fertilizer:
        return 'खते';
      case InventoryCategory.pesticide:
        return 'कीटकनाशके';
      case InventoryCategory.herbicide:
        return 'तणनाशके';
      case InventoryCategory.fungicide:
        return 'बुरशीनाशके';
      case InventoryCategory.tools:
        return 'साधने';
      case InventoryCategory.equipment:
        return 'उपकरणे';
      case InventoryCategory.fuel:
        return 'इंधन';
      case InventoryCategory.packaging:
        return 'पॅकेजिंग';
      case InventoryCategory.other:
        return 'इतर';
    }
  }

  String get icon {
    switch (this) {
      case InventoryCategory.seeds:
        return '🌱';
      case InventoryCategory.fertilizer:
        return '🧪';
      case InventoryCategory.pesticide:
        return '🐛';
      case InventoryCategory.herbicide:
        return '🌿';
      case InventoryCategory.fungicide:
        return '🍄';
      case InventoryCategory.tools:
        return '🔧';
      case InventoryCategory.equipment:
        return '🚜';
      case InventoryCategory.fuel:
        return '⛽';
      case InventoryCategory.packaging:
        return '📦';
      case InventoryCategory.other:
        return '📋';
    }
  }
}

/// Inventory usage record for tracking consumption
@HiveType(typeId: 23)
class InventoryUsage extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String itemId;

  @HiveField(2)
  final double quantityUsed;

  @HiveField(3)
  final String? plotId;

  @HiveField(4)
  final String purpose;

  @HiveField(5)
  final DateTime usedAt;

  @HiveField(6)
  final String? notes;

  const InventoryUsage({
    required this.id,
    required this.itemId,
    required this.quantityUsed,
    this.plotId,
    required this.purpose,
    required this.usedAt,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'quantityUsed': quantityUsed,
      'plotId': plotId,
      'purpose': purpose,
      'usedAt': usedAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory InventoryUsage.fromJson(Map<String, dynamic> json) {
    return InventoryUsage(
      id: json['id'] as String,
      itemId: json['itemId'] as String,
      quantityUsed: (json['quantityUsed'] as num).toDouble(),
      plotId: json['plotId'] as String?,
      purpose: json['purpose'] as String,
      usedAt: DateTime.parse(json['usedAt'] as String),
      notes: json['notes'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        itemId,
        quantityUsed,
        plotId,
        purpose,
        usedAt,
        notes,
      ];
}
