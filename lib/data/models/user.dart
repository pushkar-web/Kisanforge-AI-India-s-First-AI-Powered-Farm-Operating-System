/// KisanForge AI - User Model
/// Farmer profile with KYC and credit information

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'user.g.dart';

@HiveType(typeId: HiveTypeIds.user)
class User extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String phoneNumber;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String? nameLocal;

  @HiveField(4)
  final String? email;

  @HiveField(5)
  final String? profileImageUrl;

  @HiveField(6)
  final String? profileImageLocal;

  @HiveField(7)
  final String preferredLanguage;

  @HiveField(8)
  final String userType; // farmer, trader, fpo, agent

  @HiveField(9)
  final String? aadhaarNumber; // Masked

  @HiveField(10)
  final bool aadhaarVerified;

  @HiveField(11)
  final String? panNumber; // Masked

  @HiveField(12)
  final bool panVerified;

  @HiveField(13)
  final String? kccNumber; // Kisan Credit Card

  @HiveField(14)
  final String village;

  @HiveField(15)
  final String taluka;

  @HiveField(16)
  final String district;

  @HiveField(17)
  final String state;

  @HiveField(18)
  final String? pincode;

  @HiveField(19)
  final List<String> farmIds;

  @HiveField(20)
  final double totalLandAcres;

  @HiveField(21)
  final int? creditScore;

  @HiveField(22)
  final String? creditRating; // A, B, C, D

  @HiveField(23)
  final double? loanEligibility;

  @HiveField(24)
  final List<String>? bankAccounts;

  @HiveField(25)
  final bool isKycComplete;

  @HiveField(26)
  final String kycStatus; // pending, submitted, verified, rejected

  @HiveField(27)
  final Map<String, dynamic>? documents;

  @HiveField(28)
  final bool notificationsEnabled;

  @HiveField(29)
  final bool voiceAssistantEnabled;

  @HiveField(30)
  final String? fcmToken;

  @HiveField(31)
  final DateTime? lastActiveAt;

  @HiveField(32)
  final DateTime createdAt;

  @HiveField(33)
  final DateTime updatedAt;

  @HiveField(34)
  final bool isSynced;

  User({
    required this.id,
    required this.phoneNumber,
    required this.name,
    this.nameLocal,
    this.email,
    this.profileImageUrl,
    this.profileImageLocal,
    required this.preferredLanguage,
    required this.userType,
    this.aadhaarNumber,
    this.aadhaarVerified = false,
    this.panNumber,
    this.panVerified = false,
    this.kccNumber,
    required this.village,
    required this.taluka,
    required this.district,
    required this.state,
    this.pincode,
    required this.farmIds,
    required this.totalLandAcres,
    this.creditScore,
    this.creditRating,
    this.loanEligibility,
    this.bankAccounts,
    this.isKycComplete = false,
    required this.kycStatus,
    this.documents,
    this.notificationsEnabled = true,
    this.voiceAssistantEnabled = true,
    this.fcmToken,
    this.lastActiveAt,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      phoneNumber: json['phoneNumber'] as String,
      name: json['name'] as String,
      nameLocal: json['nameLocal'] as String?,
      email: json['email'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      profileImageLocal: json['profileImageLocal'] as String?,
      preferredLanguage: json['preferredLanguage'] as String? ?? 'mr',
      userType: json['userType'] as String? ?? 'farmer',
      aadhaarNumber: json['aadhaarNumber'] as String?,
      aadhaarVerified: json['aadhaarVerified'] as bool? ?? false,
      panNumber: json['panNumber'] as String?,
      panVerified: json['panVerified'] as bool? ?? false,
      kccNumber: json['kccNumber'] as String?,
      village: json['village'] as String,
      taluka: json['taluka'] as String,
      district: json['district'] as String,
      state: json['state'] as String,
      pincode: json['pincode'] as String?,
      farmIds: List<String>.from(json['farmIds'] as List? ?? []),
      totalLandAcres: (json['totalLandAcres'] as num?)?.toDouble() ?? 0,
      creditScore: json['creditScore'] as int?,
      creditRating: json['creditRating'] as String?,
      loanEligibility: (json['loanEligibility'] as num?)?.toDouble(),
      bankAccounts:
          json['bankAccounts'] != null
              ? List<String>.from(json['bankAccounts'] as List)
              : null,
      isKycComplete: json['isKycComplete'] as bool? ?? false,
      kycStatus: json['kycStatus'] as String? ?? 'pending',
      documents: json['documents'] as Map<String, dynamic>?,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      voiceAssistantEnabled: json['voiceAssistantEnabled'] as bool? ?? true,
      fcmToken: json['fcmToken'] as String?,
      lastActiveAt:
          json['lastActiveAt'] != null
              ? DateTime.parse(json['lastActiveAt'] as String)
              : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'name': name,
      'nameLocal': nameLocal,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'profileImageLocal': profileImageLocal,
      'preferredLanguage': preferredLanguage,
      'userType': userType,
      'aadhaarNumber': aadhaarNumber,
      'aadhaarVerified': aadhaarVerified,
      'panNumber': panNumber,
      'panVerified': panVerified,
      'kccNumber': kccNumber,
      'village': village,
      'taluka': taluka,
      'district': district,
      'state': state,
      'pincode': pincode,
      'farmIds': farmIds,
      'totalLandAcres': totalLandAcres,
      'creditScore': creditScore,
      'creditRating': creditRating,
      'loanEligibility': loanEligibility,
      'bankAccounts': bankAccounts,
      'isKycComplete': isKycComplete,
      'kycStatus': kycStatus,
      'documents': documents,
      'notificationsEnabled': notificationsEnabled,
      'voiceAssistantEnabled': voiceAssistantEnabled,
      'fcmToken': fcmToken,
      'lastActiveAt': lastActiveAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  User copyWith({
    String? id,
    String? phoneNumber,
    String? name,
    String? nameLocal,
    String? email,
    String? profileImageUrl,
    String? profileImageLocal,
    String? preferredLanguage,
    String? userType,
    String? aadhaarNumber,
    bool? aadhaarVerified,
    String? panNumber,
    bool? panVerified,
    String? kccNumber,
    String? village,
    String? taluka,
    String? district,
    String? state,
    String? pincode,
    List<String>? farmIds,
    double? totalLandAcres,
    int? creditScore,
    String? creditRating,
    double? loanEligibility,
    List<String>? bankAccounts,
    bool? isKycComplete,
    String? kycStatus,
    Map<String, dynamic>? documents,
    bool? notificationsEnabled,
    bool? voiceAssistantEnabled,
    String? fcmToken,
    DateTime? lastActiveAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      nameLocal: nameLocal ?? this.nameLocal,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      profileImageLocal: profileImageLocal ?? this.profileImageLocal,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      userType: userType ?? this.userType,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      aadhaarVerified: aadhaarVerified ?? this.aadhaarVerified,
      panNumber: panNumber ?? this.panNumber,
      panVerified: panVerified ?? this.panVerified,
      kccNumber: kccNumber ?? this.kccNumber,
      village: village ?? this.village,
      taluka: taluka ?? this.taluka,
      district: district ?? this.district,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      farmIds: farmIds ?? this.farmIds,
      totalLandAcres: totalLandAcres ?? this.totalLandAcres,
      creditScore: creditScore ?? this.creditScore,
      creditRating: creditRating ?? this.creditRating,
      loanEligibility: loanEligibility ?? this.loanEligibility,
      bankAccounts: bankAccounts ?? this.bankAccounts,
      isKycComplete: isKycComplete ?? this.isKycComplete,
      kycStatus: kycStatus ?? this.kycStatus,
      documents: documents ?? this.documents,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      voiceAssistantEnabled:
          voiceAssistantEnabled ?? this.voiceAssistantEnabled,
      fcmToken: fcmToken ?? this.fcmToken,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  bool get isFarmer => userType == 'farmer';
  bool get isTrader => userType == 'trader';
  bool get hasCreditScore => creditScore != null && creditScore! > 0;
  bool get canApplyForLoan => isKycComplete && hasCreditScore;
  String get displayLocation => '$village, $taluka, $district';
}
