// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_listing.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MarketListingAdapter extends TypeAdapter<MarketListing> {
  @override
  final int typeId = 3;

  @override
  MarketListing read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MarketListing(
      id: fields[0] as String,
      farmerId: fields[1] as String,
      farmerName: fields[2] as String,
      farmId: fields[3] as String,
      cropName: fields[4] as String,
      cropNameLocal: fields[5] as String,
      variety: fields[6] as String,
      quantityInQuintal: fields[7] as double,
      qualityGrade: fields[8] as String,
      askingPricePerQuintal: fields[9] as double,
      minimumPrice: fields[10] as double?,
      currentBidPrice: fields[11] as double?,
      currentBidderId: fields[12] as String?,
      bidCount: fields[13] as int,
      isAuction: fields[14] as bool,
      auctionEndTime: fields[15] as DateTime?,
      status: fields[16] as String,
      imageUrls: (fields[17] as List).cast<String>(),
      localImagePath: fields[18] as String?,
      harvestDate: fields[19] as DateTime,
      availableFrom: fields[20] as DateTime,
      availableTill: fields[21] as DateTime,
      description: fields[22] as String,
      descriptionLocal: fields[23] as String,
      location: fields[24] as GeoLocation,
      village: fields[25] as String,
      district: fields[26] as String,
      deliveryAvailable: fields[27] as bool,
      deliveryRadius: fields[28] as double?,
      deliveryCostPerKm: fields[29] as double?,
      certifications: fields[30] as String?,
      qualityParameters: (fields[31] as Map?)?.cast<String, dynamic>(),
      predictedPrice: fields[32] as double?,
      priceRecommendation: fields[33] as String?,
      viewCount: fields[34] as int,
      inquiryCount: fields[35] as int,
      bids: (fields[36] as List?)?.cast<Bid>(),
      createdAt: fields[37] as DateTime,
      updatedAt: fields[38] as DateTime,
      isSynced: fields[39] as bool,
      syncError: fields[40] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MarketListing obj) {
    writer
      ..writeByte(41)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.farmerId)
      ..writeByte(2)
      ..write(obj.farmerName)
      ..writeByte(3)
      ..write(obj.farmId)
      ..writeByte(4)
      ..write(obj.cropName)
      ..writeByte(5)
      ..write(obj.cropNameLocal)
      ..writeByte(6)
      ..write(obj.variety)
      ..writeByte(7)
      ..write(obj.quantityInQuintal)
      ..writeByte(8)
      ..write(obj.qualityGrade)
      ..writeByte(9)
      ..write(obj.askingPricePerQuintal)
      ..writeByte(10)
      ..write(obj.minimumPrice)
      ..writeByte(11)
      ..write(obj.currentBidPrice)
      ..writeByte(12)
      ..write(obj.currentBidderId)
      ..writeByte(13)
      ..write(obj.bidCount)
      ..writeByte(14)
      ..write(obj.isAuction)
      ..writeByte(15)
      ..write(obj.auctionEndTime)
      ..writeByte(16)
      ..write(obj.status)
      ..writeByte(17)
      ..write(obj.imageUrls)
      ..writeByte(18)
      ..write(obj.localImagePath)
      ..writeByte(19)
      ..write(obj.harvestDate)
      ..writeByte(20)
      ..write(obj.availableFrom)
      ..writeByte(21)
      ..write(obj.availableTill)
      ..writeByte(22)
      ..write(obj.description)
      ..writeByte(23)
      ..write(obj.descriptionLocal)
      ..writeByte(24)
      ..write(obj.location)
      ..writeByte(25)
      ..write(obj.village)
      ..writeByte(26)
      ..write(obj.district)
      ..writeByte(27)
      ..write(obj.deliveryAvailable)
      ..writeByte(28)
      ..write(obj.deliveryRadius)
      ..writeByte(29)
      ..write(obj.deliveryCostPerKm)
      ..writeByte(30)
      ..write(obj.certifications)
      ..writeByte(31)
      ..write(obj.qualityParameters)
      ..writeByte(32)
      ..write(obj.predictedPrice)
      ..writeByte(33)
      ..write(obj.priceRecommendation)
      ..writeByte(34)
      ..write(obj.viewCount)
      ..writeByte(35)
      ..write(obj.inquiryCount)
      ..writeByte(36)
      ..write(obj.bids)
      ..writeByte(37)
      ..write(obj.createdAt)
      ..writeByte(38)
      ..write(obj.updatedAt)
      ..writeByte(39)
      ..write(obj.isSynced)
      ..writeByte(40)
      ..write(obj.syncError);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarketListingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BidAdapter extends TypeAdapter<Bid> {
  @override
  final int typeId = 102;

  @override
  Bid read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Bid(
      id: fields[0] as String,
      bidderId: fields[1] as String,
      bidderName: fields[2] as String,
      bidderType: fields[3] as String,
      pricePerQuintal: fields[4] as double,
      quantityRequested: fields[5] as double,
      pickupAvailable: fields[6] as bool,
      pickupDate: fields[7] as DateTime?,
      message: fields[8] as String?,
      status: fields[9] as String,
      createdAt: fields[10] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Bid obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.bidderId)
      ..writeByte(2)
      ..write(obj.bidderName)
      ..writeByte(3)
      ..write(obj.bidderType)
      ..writeByte(4)
      ..write(obj.pricePerQuintal)
      ..writeByte(5)
      ..write(obj.quantityRequested)
      ..writeByte(6)
      ..write(obj.pickupAvailable)
      ..writeByte(7)
      ..write(obj.pickupDate)
      ..writeByte(8)
      ..write(obj.message)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BidAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
