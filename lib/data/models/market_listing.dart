/// KisanForge AI - Market Listing Model
/// Crop listing for marketplace with auction support

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import 'geo_location.dart';

part 'market_listing.g.dart';

@HiveType(typeId: HiveTypeIds.marketListing)
class MarketListing extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String farmerId;

  @HiveField(2)
  final String farmerName;

  @HiveField(3)
  final String farmId;

  @HiveField(4)
  final String cropName;

  @HiveField(5)
  final String cropNameLocal;

  @HiveField(6)
  final String variety;

  @HiveField(7)
  final double quantityInQuintal;

  @HiveField(8)
  final String qualityGrade; // A, B, C

  @HiveField(9)
  final double askingPricePerQuintal;

  @HiveField(10)
  final double? minimumPrice;

  @HiveField(11)
  final double? currentBidPrice;

  @HiveField(12)
  final String? currentBidderId;

  @HiveField(13)
  final int bidCount;

  @HiveField(14)
  final bool isAuction;

  @HiveField(15)
  final DateTime? auctionEndTime;

  @HiveField(16)
  final String status; // draft, active, pending, sold, expired, cancelled

  @HiveField(17)
  final List<String> imageUrls;

  @HiveField(18)
  final String? localImagePath;

  @HiveField(19)
  final DateTime harvestDate;

  @HiveField(20)
  final DateTime availableFrom;

  @HiveField(21)
  final DateTime availableTill;

  @HiveField(22)
  final String description;

  @HiveField(23)
  final String descriptionLocal;

  @HiveField(24)
  final GeoLocation location;

  @HiveField(25)
  final String village;

  @HiveField(26)
  final String district;

  @HiveField(27)
  final bool deliveryAvailable;

  @HiveField(28)
  final double? deliveryRadius; // in km

  @HiveField(29)
  final double? deliveryCostPerKm;

  @HiveField(30)
  final String? certifications; // organic, fssai, etc.

  @HiveField(31)
  final Map<String, dynamic>? qualityParameters;

  @HiveField(32)
  final double? predictedPrice; // AI predicted market price

  @HiveField(33)
  final String? priceRecommendation;

  @HiveField(34)
  final int viewCount;

  @HiveField(35)
  final int inquiryCount;

  @HiveField(36)
  final List<Bid>? bids;

  @HiveField(37)
  final DateTime createdAt;

  @HiveField(38)
  final DateTime updatedAt;

  @HiveField(39)
  final bool isSynced;

  @HiveField(40)
  final String? syncError;

  MarketListing({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.farmId,
    required this.cropName,
    required this.cropNameLocal,
    required this.variety,
    required this.quantityInQuintal,
    required this.qualityGrade,
    required this.askingPricePerQuintal,
    this.minimumPrice,
    this.currentBidPrice,
    this.currentBidderId,
    this.bidCount = 0,
    this.isAuction = false,
    this.auctionEndTime,
    required this.status,
    required this.imageUrls,
    this.localImagePath,
    required this.harvestDate,
    required this.availableFrom,
    required this.availableTill,
    required this.description,
    required this.descriptionLocal,
    required this.location,
    required this.village,
    required this.district,
    this.deliveryAvailable = false,
    this.deliveryRadius,
    this.deliveryCostPerKm,
    this.certifications,
    this.qualityParameters,
    this.predictedPrice,
    this.priceRecommendation,
    this.viewCount = 0,
    this.inquiryCount = 0,
    this.bids,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.syncError,
  });

  factory MarketListing.fromJson(Map<String, dynamic> json) {
    return MarketListing(
      id: json['id'] as String,
      farmerId: json['farmerId'] as String,
      farmerName: json['farmerName'] as String,
      farmId: json['farmId'] as String,
      cropName: json['cropName'] as String,
      cropNameLocal: json['cropNameLocal'] as String,
      variety: json['variety'] as String,
      quantityInQuintal: (json['quantityInQuintal'] as num).toDouble(),
      qualityGrade: json['qualityGrade'] as String,
      askingPricePerQuintal: (json['askingPricePerQuintal'] as num).toDouble(),
      minimumPrice: (json['minimumPrice'] as num?)?.toDouble(),
      currentBidPrice: (json['currentBidPrice'] as num?)?.toDouble(),
      currentBidderId: json['currentBidderId'] as String?,
      bidCount: json['bidCount'] as int? ?? 0,
      isAuction: json['isAuction'] as bool? ?? false,
      auctionEndTime: json['auctionEndTime'] != null
          ? DateTime.parse(json['auctionEndTime'] as String)
          : null,
      status: json['status'] as String,
      imageUrls: List<String>.from(json['imageUrls'] as List? ?? []),
      localImagePath: json['localImagePath'] as String?,
      harvestDate: DateTime.parse(json['harvestDate'] as String),
      availableFrom: DateTime.parse(json['availableFrom'] as String),
      availableTill: DateTime.parse(json['availableTill'] as String),
      description: json['description'] as String,
      descriptionLocal: json['descriptionLocal'] as String,
      location: GeoLocation.fromJson(json['location'] as Map<String, dynamic>),
      village: json['village'] as String,
      district: json['district'] as String,
      deliveryAvailable: json['deliveryAvailable'] as bool? ?? false,
      deliveryRadius: (json['deliveryRadius'] as num?)?.toDouble(),
      deliveryCostPerKm: (json['deliveryCostPerKm'] as num?)?.toDouble(),
      certifications: json['certifications'] as String?,
      qualityParameters: json['qualityParameters'] as Map<String, dynamic>?,
      predictedPrice: (json['predictedPrice'] as num?)?.toDouble(),
      priceRecommendation: json['priceRecommendation'] as String?,
      viewCount: json['viewCount'] as int? ?? 0,
      inquiryCount: json['inquiryCount'] as int? ?? 0,
      bids: json['bids'] != null
          ? (json['bids'] as List)
              .map((e) => Bid.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSynced: json['isSynced'] as bool? ?? true,
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'farmId': farmId,
      'cropName': cropName,
      'cropNameLocal': cropNameLocal,
      'variety': variety,
      'quantityInQuintal': quantityInQuintal,
      'qualityGrade': qualityGrade,
      'askingPricePerQuintal': askingPricePerQuintal,
      'minimumPrice': minimumPrice,
      'currentBidPrice': currentBidPrice,
      'currentBidderId': currentBidderId,
      'bidCount': bidCount,
      'isAuction': isAuction,
      'auctionEndTime': auctionEndTime?.toIso8601String(),
      'status': status,
      'imageUrls': imageUrls,
      'localImagePath': localImagePath,
      'harvestDate': harvestDate.toIso8601String(),
      'availableFrom': availableFrom.toIso8601String(),
      'availableTill': availableTill.toIso8601String(),
      'description': description,
      'descriptionLocal': descriptionLocal,
      'location': location.toJson(),
      'village': village,
      'district': district,
      'deliveryAvailable': deliveryAvailable,
      'deliveryRadius': deliveryRadius,
      'deliveryCostPerKm': deliveryCostPerKm,
      'certifications': certifications,
      'qualityParameters': qualityParameters,
      'predictedPrice': predictedPrice,
      'priceRecommendation': priceRecommendation,
      'viewCount': viewCount,
      'inquiryCount': inquiryCount,
      'bids': bids?.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
      'syncError': syncError,
    };
  }

  MarketListing copyWith({
    String? id,
    String? farmerId,
    String? farmerName,
    String? farmId,
    String? cropName,
    String? cropNameLocal,
    String? variety,
    double? quantityInQuintal,
    String? qualityGrade,
    double? askingPricePerQuintal,
    double? minimumPrice,
    double? currentBidPrice,
    String? currentBidderId,
    int? bidCount,
    bool? isAuction,
    DateTime? auctionEndTime,
    String? status,
    List<String>? imageUrls,
    String? localImagePath,
    DateTime? harvestDate,
    DateTime? availableFrom,
    DateTime? availableTill,
    String? description,
    String? descriptionLocal,
    GeoLocation? location,
    String? village,
    String? district,
    bool? deliveryAvailable,
    double? deliveryRadius,
    double? deliveryCostPerKm,
    String? certifications,
    Map<String, dynamic>? qualityParameters,
    double? predictedPrice,
    String? priceRecommendation,
    int? viewCount,
    int? inquiryCount,
    List<Bid>? bids,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    String? syncError,
  }) {
    return MarketListing(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      farmId: farmId ?? this.farmId,
      cropName: cropName ?? this.cropName,
      cropNameLocal: cropNameLocal ?? this.cropNameLocal,
      variety: variety ?? this.variety,
      quantityInQuintal: quantityInQuintal ?? this.quantityInQuintal,
      qualityGrade: qualityGrade ?? this.qualityGrade,
      askingPricePerQuintal:
          askingPricePerQuintal ?? this.askingPricePerQuintal,
      minimumPrice: minimumPrice ?? this.minimumPrice,
      currentBidPrice: currentBidPrice ?? this.currentBidPrice,
      currentBidderId: currentBidderId ?? this.currentBidderId,
      bidCount: bidCount ?? this.bidCount,
      isAuction: isAuction ?? this.isAuction,
      auctionEndTime: auctionEndTime ?? this.auctionEndTime,
      status: status ?? this.status,
      imageUrls: imageUrls ?? this.imageUrls,
      localImagePath: localImagePath ?? this.localImagePath,
      harvestDate: harvestDate ?? this.harvestDate,
      availableFrom: availableFrom ?? this.availableFrom,
      availableTill: availableTill ?? this.availableTill,
      description: description ?? this.description,
      descriptionLocal: descriptionLocal ?? this.descriptionLocal,
      location: location ?? this.location,
      village: village ?? this.village,
      district: district ?? this.district,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      deliveryRadius: deliveryRadius ?? this.deliveryRadius,
      deliveryCostPerKm: deliveryCostPerKm ?? this.deliveryCostPerKm,
      certifications: certifications ?? this.certifications,
      qualityParameters: qualityParameters ?? this.qualityParameters,
      predictedPrice: predictedPrice ?? this.predictedPrice,
      priceRecommendation: priceRecommendation ?? this.priceRecommendation,
      viewCount: viewCount ?? this.viewCount,
      inquiryCount: inquiryCount ?? this.inquiryCount,
      bids: bids ?? this.bids,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
    );
  }

  double get totalValue => quantityInQuintal * askingPricePerQuintal;
  bool get isActive => status == 'active';
  bool get isExpired => availableTill.isBefore(DateTime.now());
  bool get hasBids => bidCount > 0;

  // Convenience getter aliases for UI compatibility
  String get sellerId => farmerId;
  List<String> get images => imageUrls;
  double get quantity => quantityInQuintal;
  double get pricePerUnit => askingPricePerQuintal;
  String get unit => 'Quintal';
  double?
      distanceFromUser; // This can be set dynamically based on user location
}

/// Bid model for reverse auction
@HiveType(typeId: 102)
class Bid {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String bidderId;

  @HiveField(2)
  final String bidderName;

  @HiveField(3)
  final String bidderType; // trader, fpo, processor, retailer

  @HiveField(4)
  final double pricePerQuintal;

  @HiveField(5)
  final double quantityRequested;

  @HiveField(6)
  final bool pickupAvailable;

  @HiveField(7)
  final DateTime? pickupDate;

  @HiveField(8)
  final String? message;

  @HiveField(9)
  final String status; // pending, accepted, rejected, withdrawn

  @HiveField(10)
  final DateTime createdAt;

  Bid({
    required this.id,
    required this.bidderId,
    required this.bidderName,
    required this.bidderType,
    required this.pricePerQuintal,
    required this.quantityRequested,
    this.pickupAvailable = true,
    this.pickupDate,
    this.message,
    required this.status,
    required this.createdAt,
  });

  factory Bid.fromJson(Map<String, dynamic> json) {
    return Bid(
      id: json['id'] as String,
      bidderId: json['bidderId'] as String,
      bidderName: json['bidderName'] as String,
      bidderType: json['bidderType'] as String,
      pricePerQuintal: (json['pricePerQuintal'] as num).toDouble(),
      quantityRequested: (json['quantityRequested'] as num).toDouble(),
      pickupAvailable: json['pickupAvailable'] as bool? ?? true,
      pickupDate: json['pickupDate'] != null
          ? DateTime.parse(json['pickupDate'] as String)
          : null,
      message: json['message'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bidderId': bidderId,
      'bidderName': bidderName,
      'bidderType': bidderType,
      'pricePerQuintal': pricePerQuintal,
      'quantityRequested': quantityRequested,
      'pickupAvailable': pickupAvailable,
      'pickupDate': pickupDate?.toIso8601String(),
      'message': message,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
