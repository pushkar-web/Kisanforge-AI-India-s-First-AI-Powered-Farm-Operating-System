// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_application.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LoanApplicationAdapter extends TypeAdapter<LoanApplication> {
  @override
  final int typeId = 8;

  @override
  LoanApplication read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanApplication(
      id: fields[0] as String,
      userId: fields[1] as String,
      farmId: fields[2] as String,
      loanType: fields[3] as String,
      requestedAmount: fields[4] as double,
      approvedAmount: fields[5] as double?,
      interestRate: fields[6] as double?,
      tenureMonths: fields[7] as int?,
      purpose: fields[8] as String,
      purposeLocal: fields[9] as String,
      status: fields[10] as String,
      bankName: fields[11] as String?,
      branchCode: fields[12] as String?,
      applicationNumber: fields[13] as String?,
      creditScore: fields[14] as int?,
      creditRating: fields[15] as String?,
      creditFactors: (fields[16] as Map?)?.cast<String, dynamic>(),
      requiredDocuments: (fields[17] as List?)?.cast<String>(),
      uploadedDocuments: (fields[18] as Map?)?.cast<String, String>(),
      missingDocuments: (fields[19] as List?)?.cast<String>(),
      emi: fields[20] as double?,
      submittedAt: fields[21] as DateTime?,
      reviewedAt: fields[22] as DateTime?,
      approvedAt: fields[23] as DateTime?,
      disbursedAt: fields[24] as DateTime?,
      rejectionReason: fields[25] as String?,
      rejectionReasonLocal: fields[26] as String?,
      agentId: fields[27] as String?,
      agentNotes: fields[28] as String?,
      farmAnalysis: (fields[29] as Map?)?.cast<String, dynamic>(),
      eligibilityScore: fields[30] as double?,
      createdAt: fields[31] as DateTime,
      updatedAt: fields[32] as DateTime,
      isSynced: fields[33] as bool,
      syncError: fields[34] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LoanApplication obj) {
    writer
      ..writeByte(35)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.farmId)
      ..writeByte(3)
      ..write(obj.loanType)
      ..writeByte(4)
      ..write(obj.requestedAmount)
      ..writeByte(5)
      ..write(obj.approvedAmount)
      ..writeByte(6)
      ..write(obj.interestRate)
      ..writeByte(7)
      ..write(obj.tenureMonths)
      ..writeByte(8)
      ..write(obj.purpose)
      ..writeByte(9)
      ..write(obj.purposeLocal)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.bankName)
      ..writeByte(12)
      ..write(obj.branchCode)
      ..writeByte(13)
      ..write(obj.applicationNumber)
      ..writeByte(14)
      ..write(obj.creditScore)
      ..writeByte(15)
      ..write(obj.creditRating)
      ..writeByte(16)
      ..write(obj.creditFactors)
      ..writeByte(17)
      ..write(obj.requiredDocuments)
      ..writeByte(18)
      ..write(obj.uploadedDocuments)
      ..writeByte(19)
      ..write(obj.missingDocuments)
      ..writeByte(20)
      ..write(obj.emi)
      ..writeByte(21)
      ..write(obj.submittedAt)
      ..writeByte(22)
      ..write(obj.reviewedAt)
      ..writeByte(23)
      ..write(obj.approvedAt)
      ..writeByte(24)
      ..write(obj.disbursedAt)
      ..writeByte(25)
      ..write(obj.rejectionReason)
      ..writeByte(26)
      ..write(obj.rejectionReasonLocal)
      ..writeByte(27)
      ..write(obj.agentId)
      ..writeByte(28)
      ..write(obj.agentNotes)
      ..writeByte(29)
      ..write(obj.farmAnalysis)
      ..writeByte(30)
      ..write(obj.eligibilityScore)
      ..writeByte(31)
      ..write(obj.createdAt)
      ..writeByte(32)
      ..write(obj.updatedAt)
      ..writeByte(33)
      ..write(obj.isSynced)
      ..writeByte(34)
      ..write(obj.syncError);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanApplicationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
