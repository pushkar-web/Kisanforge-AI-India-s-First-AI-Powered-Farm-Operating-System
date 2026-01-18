// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return User(
      id: fields[0] as String,
      phoneNumber: fields[1] as String,
      name: fields[2] as String,
      nameLocal: fields[3] as String?,
      email: fields[4] as String?,
      profileImageUrl: fields[5] as String?,
      profileImageLocal: fields[6] as String?,
      preferredLanguage: fields[7] as String,
      userType: fields[8] as String,
      aadhaarNumber: fields[9] as String?,
      aadhaarVerified: fields[10] as bool,
      panNumber: fields[11] as String?,
      panVerified: fields[12] as bool,
      kccNumber: fields[13] as String?,
      village: fields[14] as String,
      taluka: fields[15] as String,
      district: fields[16] as String,
      state: fields[17] as String,
      pincode: fields[18] as String?,
      farmIds: (fields[19] as List).cast<String>(),
      totalLandAcres: fields[20] as double,
      creditScore: fields[21] as int?,
      creditRating: fields[22] as String?,
      loanEligibility: fields[23] as double?,
      bankAccounts: (fields[24] as List?)?.cast<String>(),
      isKycComplete: fields[25] as bool,
      kycStatus: fields[26] as String,
      documents: (fields[27] as Map?)?.cast<String, dynamic>(),
      notificationsEnabled: fields[28] as bool,
      voiceAssistantEnabled: fields[29] as bool,
      fcmToken: fields[30] as String?,
      lastActiveAt: fields[31] as DateTime?,
      createdAt: fields[32] as DateTime,
      updatedAt: fields[33] as DateTime,
      isSynced: fields[34] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeByte(35)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.phoneNumber)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.nameLocal)
      ..writeByte(4)
      ..write(obj.email)
      ..writeByte(5)
      ..write(obj.profileImageUrl)
      ..writeByte(6)
      ..write(obj.profileImageLocal)
      ..writeByte(7)
      ..write(obj.preferredLanguage)
      ..writeByte(8)
      ..write(obj.userType)
      ..writeByte(9)
      ..write(obj.aadhaarNumber)
      ..writeByte(10)
      ..write(obj.aadhaarVerified)
      ..writeByte(11)
      ..write(obj.panNumber)
      ..writeByte(12)
      ..write(obj.panVerified)
      ..writeByte(13)
      ..write(obj.kccNumber)
      ..writeByte(14)
      ..write(obj.village)
      ..writeByte(15)
      ..write(obj.taluka)
      ..writeByte(16)
      ..write(obj.district)
      ..writeByte(17)
      ..write(obj.state)
      ..writeByte(18)
      ..write(obj.pincode)
      ..writeByte(19)
      ..write(obj.farmIds)
      ..writeByte(20)
      ..write(obj.totalLandAcres)
      ..writeByte(21)
      ..write(obj.creditScore)
      ..writeByte(22)
      ..write(obj.creditRating)
      ..writeByte(23)
      ..write(obj.loanEligibility)
      ..writeByte(24)
      ..write(obj.bankAccounts)
      ..writeByte(25)
      ..write(obj.isKycComplete)
      ..writeByte(26)
      ..write(obj.kycStatus)
      ..writeByte(27)
      ..write(obj.documents)
      ..writeByte(28)
      ..write(obj.notificationsEnabled)
      ..writeByte(29)
      ..write(obj.voiceAssistantEnabled)
      ..writeByte(30)
      ..write(obj.fcmToken)
      ..writeByte(31)
      ..write(obj.lastActiveAt)
      ..writeByte(32)
      ..write(obj.createdAt)
      ..writeByte(33)
      ..write(obj.updatedAt)
      ..writeByte(34)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
