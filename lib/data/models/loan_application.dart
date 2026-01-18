/// KisanForge AI - Loan Application Model
/// Credit scoring and loan eligibility

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'loan_application.g.dart';

@HiveType(typeId: HiveTypeIds.loanApplication)
class LoanApplication extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String farmId;

  @HiveField(3)
  final String loanType; // crop_loan, kcc, equipment_loan, etc.

  @HiveField(4)
  final double requestedAmount;

  @HiveField(5)
  final double? approvedAmount;

  @HiveField(6)
  final double? interestRate;

  @HiveField(7)
  final int? tenureMonths;

  @HiveField(8)
  final String purpose;

  @HiveField(9)
  final String purposeLocal;

  @HiveField(10)
  final String status; // draft, submitted, under_review, approved, rejected, disbursed

  @HiveField(11)
  final String? bankName;

  @HiveField(12)
  final String? branchCode;

  @HiveField(13)
  final String? applicationNumber;

  @HiveField(14)
  final int? creditScore;

  @HiveField(15)
  final String? creditRating;

  @HiveField(16)
  final Map<String, dynamic>? creditFactors;

  @HiveField(17)
  final List<String>? requiredDocuments;

  @HiveField(18)
  final Map<String, String>? uploadedDocuments;

  @HiveField(19)
  final List<String>? missingDocuments;

  @HiveField(20)
  final double? emi;

  @HiveField(21)
  final DateTime? submittedAt;

  @HiveField(22)
  final DateTime? reviewedAt;

  @HiveField(23)
  final DateTime? approvedAt;

  @HiveField(24)
  final DateTime? disbursedAt;

  @HiveField(25)
  final String? rejectionReason;

  @HiveField(26)
  final String? rejectionReasonLocal;

  @HiveField(27)
  final String? agentId;

  @HiveField(28)
  final String? agentNotes;

  @HiveField(29)
  final Map<String, dynamic>? farmAnalysis; // AI-generated farm analysis

  @HiveField(30)
  final double? eligibilityScore; // AI-calculated eligibility

  @HiveField(31)
  final DateTime createdAt;

  @HiveField(32)
  final DateTime updatedAt;

  @HiveField(33)
  final bool isSynced;

  @HiveField(34)
  final String? syncError;

  LoanApplication({
    required this.id,
    required this.userId,
    required this.farmId,
    required this.loanType,
    required this.requestedAmount,
    this.approvedAmount,
    this.interestRate,
    this.tenureMonths,
    required this.purpose,
    required this.purposeLocal,
    required this.status,
    this.bankName,
    this.branchCode,
    this.applicationNumber,
    this.creditScore,
    this.creditRating,
    this.creditFactors,
    this.requiredDocuments,
    this.uploadedDocuments,
    this.missingDocuments,
    this.emi,
    this.submittedAt,
    this.reviewedAt,
    this.approvedAt,
    this.disbursedAt,
    this.rejectionReason,
    this.rejectionReasonLocal,
    this.agentId,
    this.agentNotes,
    this.farmAnalysis,
    this.eligibilityScore,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.syncError,
  });

  factory LoanApplication.fromJson(Map<String, dynamic> json) {
    return LoanApplication(
      id: json['id'] as String,
      userId: json['userId'] as String,
      farmId: json['farmId'] as String,
      loanType: json['loanType'] as String,
      requestedAmount: (json['requestedAmount'] as num).toDouble(),
      approvedAmount: (json['approvedAmount'] as num?)?.toDouble(),
      interestRate: (json['interestRate'] as num?)?.toDouble(),
      tenureMonths: json['tenureMonths'] as int?,
      purpose: json['purpose'] as String,
      purposeLocal: json['purposeLocal'] as String,
      status: json['status'] as String,
      bankName: json['bankName'] as String?,
      branchCode: json['branchCode'] as String?,
      applicationNumber: json['applicationNumber'] as String?,
      creditScore: json['creditScore'] as int?,
      creditRating: json['creditRating'] as String?,
      creditFactors: json['creditFactors'] as Map<String, dynamic>?,
      requiredDocuments:
          json['requiredDocuments'] != null
              ? List<String>.from(json['requiredDocuments'] as List)
              : null,
      uploadedDocuments:
          json['uploadedDocuments'] != null
              ? Map<String, String>.from(json['uploadedDocuments'] as Map)
              : null,
      missingDocuments:
          json['missingDocuments'] != null
              ? List<String>.from(json['missingDocuments'] as List)
              : null,
      emi: (json['emi'] as num?)?.toDouble(),
      submittedAt:
          json['submittedAt'] != null
              ? DateTime.parse(json['submittedAt'] as String)
              : null,
      reviewedAt:
          json['reviewedAt'] != null
              ? DateTime.parse(json['reviewedAt'] as String)
              : null,
      approvedAt:
          json['approvedAt'] != null
              ? DateTime.parse(json['approvedAt'] as String)
              : null,
      disbursedAt:
          json['disbursedAt'] != null
              ? DateTime.parse(json['disbursedAt'] as String)
              : null,
      rejectionReason: json['rejectionReason'] as String?,
      rejectionReasonLocal: json['rejectionReasonLocal'] as String?,
      agentId: json['agentId'] as String?,
      agentNotes: json['agentNotes'] as String?,
      farmAnalysis: json['farmAnalysis'] as Map<String, dynamic>?,
      eligibilityScore: (json['eligibilityScore'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSynced: json['isSynced'] as bool? ?? true,
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'farmId': farmId,
      'loanType': loanType,
      'requestedAmount': requestedAmount,
      'approvedAmount': approvedAmount,
      'interestRate': interestRate,
      'tenureMonths': tenureMonths,
      'purpose': purpose,
      'purposeLocal': purposeLocal,
      'status': status,
      'bankName': bankName,
      'branchCode': branchCode,
      'applicationNumber': applicationNumber,
      'creditScore': creditScore,
      'creditRating': creditRating,
      'creditFactors': creditFactors,
      'requiredDocuments': requiredDocuments,
      'uploadedDocuments': uploadedDocuments,
      'missingDocuments': missingDocuments,
      'emi': emi,
      'submittedAt': submittedAt?.toIso8601String(),
      'reviewedAt': reviewedAt?.toIso8601String(),
      'approvedAt': approvedAt?.toIso8601String(),
      'disbursedAt': disbursedAt?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'rejectionReasonLocal': rejectionReasonLocal,
      'agentId': agentId,
      'agentNotes': agentNotes,
      'farmAnalysis': farmAnalysis,
      'eligibilityScore': eligibilityScore,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
      'syncError': syncError,
    };
  }

  LoanApplication copyWith({
    String? id,
    String? userId,
    String? farmId,
    String? loanType,
    double? requestedAmount,
    double? approvedAmount,
    double? interestRate,
    int? tenureMonths,
    String? purpose,
    String? purposeLocal,
    String? status,
    String? bankName,
    String? branchCode,
    String? applicationNumber,
    int? creditScore,
    String? creditRating,
    Map<String, dynamic>? creditFactors,
    List<String>? requiredDocuments,
    Map<String, String>? uploadedDocuments,
    List<String>? missingDocuments,
    double? emi,
    DateTime? submittedAt,
    DateTime? reviewedAt,
    DateTime? approvedAt,
    DateTime? disbursedAt,
    String? rejectionReason,
    String? rejectionReasonLocal,
    String? agentId,
    String? agentNotes,
    Map<String, dynamic>? farmAnalysis,
    double? eligibilityScore,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    String? syncError,
  }) {
    return LoanApplication(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      farmId: farmId ?? this.farmId,
      loanType: loanType ?? this.loanType,
      requestedAmount: requestedAmount ?? this.requestedAmount,
      approvedAmount: approvedAmount ?? this.approvedAmount,
      interestRate: interestRate ?? this.interestRate,
      tenureMonths: tenureMonths ?? this.tenureMonths,
      purpose: purpose ?? this.purpose,
      purposeLocal: purposeLocal ?? this.purposeLocal,
      status: status ?? this.status,
      bankName: bankName ?? this.bankName,
      branchCode: branchCode ?? this.branchCode,
      applicationNumber: applicationNumber ?? this.applicationNumber,
      creditScore: creditScore ?? this.creditScore,
      creditRating: creditRating ?? this.creditRating,
      creditFactors: creditFactors ?? this.creditFactors,
      requiredDocuments: requiredDocuments ?? this.requiredDocuments,
      uploadedDocuments: uploadedDocuments ?? this.uploadedDocuments,
      missingDocuments: missingDocuments ?? this.missingDocuments,
      emi: emi ?? this.emi,
      submittedAt: submittedAt ?? this.submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      disbursedAt: disbursedAt ?? this.disbursedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      rejectionReasonLocal: rejectionReasonLocal ?? this.rejectionReasonLocal,
      agentId: agentId ?? this.agentId,
      agentNotes: agentNotes ?? this.agentNotes,
      farmAnalysis: farmAnalysis ?? this.farmAnalysis,
      eligibilityScore: eligibilityScore ?? this.eligibilityScore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
    );
  }

  bool get isPending => status == 'draft' || status == 'submitted';
  bool get isUnderReview => status == 'under_review';
  bool get isApproved => status == 'approved' || status == 'disbursed';
  bool get isRejected => status == 'rejected';
  bool get canEdit => status == 'draft';
  bool get hasAllDocuments =>
      missingDocuments == null || missingDocuments!.isEmpty;

  String get statusDisplay {
    switch (status) {
      case 'draft':
        return 'Draft';
      case 'submitted':
        return 'Submitted';
      case 'under_review':
        return 'Under Review';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'disbursed':
        return 'Disbursed';
      default:
        return status;
    }
  }
}

/// Credit Score Factors
class CreditScoreFactors {
  final double landOwnershipScore;
  final double repaymentHistoryScore;
  final double cropDiversityScore;
  final double irrigationScore;
  final double marketAccessScore;
  final double insuranceScore;
  final double governmentSchemeScore;
  final double overallScore;

  CreditScoreFactors({
    required this.landOwnershipScore,
    required this.repaymentHistoryScore,
    required this.cropDiversityScore,
    required this.irrigationScore,
    required this.marketAccessScore,
    required this.insuranceScore,
    required this.governmentSchemeScore,
    required this.overallScore,
  });

  factory CreditScoreFactors.fromJson(Map<String, dynamic> json) {
    return CreditScoreFactors(
      landOwnershipScore: (json['landOwnershipScore'] as num).toDouble(),
      repaymentHistoryScore: (json['repaymentHistoryScore'] as num).toDouble(),
      cropDiversityScore: (json['cropDiversityScore'] as num).toDouble(),
      irrigationScore: (json['irrigationScore'] as num).toDouble(),
      marketAccessScore: (json['marketAccessScore'] as num).toDouble(),
      insuranceScore: (json['insuranceScore'] as num).toDouble(),
      governmentSchemeScore: (json['governmentSchemeScore'] as num).toDouble(),
      overallScore: (json['overallScore'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'landOwnershipScore': landOwnershipScore,
      'repaymentHistoryScore': repaymentHistoryScore,
      'cropDiversityScore': cropDiversityScore,
      'irrigationScore': irrigationScore,
      'marketAccessScore': marketAccessScore,
      'insuranceScore': insuranceScore,
      'governmentSchemeScore': governmentSchemeScore,
      'overallScore': overallScore,
    };
  }

  String get rating {
    if (overallScore >= 80) return 'A';
    if (overallScore >= 60) return 'B';
    if (overallScore >= 40) return 'C';
    return 'D';
  }
}
