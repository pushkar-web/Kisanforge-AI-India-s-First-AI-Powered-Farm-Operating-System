/// KisanForge AI - Government Schemes Service
/// Integration with Indian government agricultural schemes

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Government Schemes Service for Indian Farmers
class GovernmentSchemesService {
  static final GovernmentSchemesService _instance =
      GovernmentSchemesService._internal();
  factory GovernmentSchemesService() => _instance;
  GovernmentSchemesService._internal();

  final _schemesController =
      StreamController<List<GovernmentScheme>>.broadcast();
  Stream<List<GovernmentScheme>> get schemesStream => _schemesController.stream;

  /// Get all available government schemes
  Future<List<GovernmentScheme>> getAllSchemes() async {
    // In production, this would fetch from government APIs
    return _getAllSchemes();
  }

  /// Get schemes applicable to a farmer based on their profile
  Future<List<GovernmentScheme>> getApplicableSchemes({
    required String state,
    required double landHolding,
    required List<String> crops,
    bool isMarginalFarmer = false,
    bool isSCSTOBC = false,
    bool isWoman = false,
    int? age,
  }) async {
    final allSchemes = await getAllSchemes();

    return allSchemes.where((scheme) {
      // Filter by state
      if (scheme.availableStates.isNotEmpty &&
          !scheme.availableStates.contains(state) &&
          !scheme.availableStates.contains('All India')) {
        return false;
      }

      // Filter by land holding
      if (scheme.maxLandHolding != null &&
          landHolding > scheme.maxLandHolding!) {
        return false;
      }

      // Filter by category
      if (scheme.forMarginalFarmersOnly && !isMarginalFarmer) {
        return false;
      }

      if (scheme.forSCSTOBCOnly && !isSCSTOBC) {
        return false;
      }

      if (scheme.forWomenOnly && !isWoman) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Get scheme details by ID
  Future<GovernmentScheme?> getSchemeDetails(String schemeId) async {
    final schemes = await getAllSchemes();
    return schemes.firstWhere(
      (s) => s.id == schemeId,
      orElse: () => throw Exception('Scheme not found'),
    );
  }

  /// Check eligibility for a specific scheme
  Future<EligibilityResult> checkEligibility({
    required String schemeId,
    required FarmerProfile profile,
  }) async {
    final scheme = await getSchemeDetails(schemeId);
    if (scheme == null) {
      return EligibilityResult(
        isEligible: false,
        reason: 'Scheme not found',
        reasonLocal: 'योजना उपलब्ध नाही',
      );
    }

    final issues = <String>[];
    final issuesLocal = <String>[];

    // Check land holding
    if (scheme.maxLandHolding != null &&
        profile.landHolding > scheme.maxLandHolding!) {
      issues.add('Land holding exceeds ${scheme.maxLandHolding} hectares');
      issuesLocal.add('जमीन ${scheme.maxLandHolding} हेक्टरपेक्षा जास्त आहे');
    }

    // Check category
    if (scheme.forMarginalFarmersOnly && !profile.isMarginalFarmer) {
      issues.add('Only for marginal farmers (less than 1 hectare)');
      issuesLocal.add('केवळ अल्पभूधारक शेतकऱ्यांसाठी (1 हेक्टरपेक्षा कमी)');
    }

    if (scheme.forSCSTOBCOnly && !profile.isSCSTOBC) {
      issues.add('Only for SC/ST/OBC category');
      issuesLocal.add('केवळ अनुसूचित जाती/जमाती/इतर मागासवर्गासाठी');
    }

    if (scheme.forWomenOnly && !profile.isWoman) {
      issues.add('Only for women farmers');
      issuesLocal.add('केवळ महिला शेतकऱ्यांसाठी');
    }

    // Check state
    if (scheme.availableStates.isNotEmpty &&
        !scheme.availableStates.contains(profile.state) &&
        !scheme.availableStates.contains('All India')) {
      issues.add('Not available in ${profile.state}');
      issuesLocal.add('${profile.state} मध्ये उपलब्ध नाही');
    }

    if (issues.isEmpty) {
      return EligibilityResult(
        isEligible: true,
        reason: 'You are eligible for this scheme',
        reasonLocal: 'तुम्ही या योजनेसाठी पात्र आहात',
        nextSteps: scheme.applicationProcess,
        requiredDocuments: scheme.requiredDocuments,
      );
    }

    return EligibilityResult(
      isEligible: false,
      reason: issues.join('. '),
      reasonLocal: issuesLocal.join('. '),
    );
  }

  /// Get application status
  Future<ApplicationStatus?> getApplicationStatus({
    required String schemeId,
    required String applicationId,
  }) async {
    // In production, this would check actual government APIs
    return ApplicationStatus(
      applicationId: applicationId,
      schemeId: schemeId,
      status: 'Under Review',
      statusLocal: 'विचाराधीन',
      submittedDate: DateTime.now().subtract(const Duration(days: 15)),
      lastUpdated: DateTime.now().subtract(const Duration(days: 2)),
      remarks: 'Documents verification in progress',
      remarksLocal: 'दस्तऐवज पडताळणी सुरू आहे',
    );
  }

  /// Get saved/bookmarked schemes
  Future<List<String>> getSavedSchemes() async {
    try {
      final box = await Hive.openBox<String>('saved_schemes');
      return box.values.toList();
    } catch (e) {
      return [];
    }
  }

  /// Save a scheme
  Future<void> saveScheme(String schemeId) async {
    try {
      final box = await Hive.openBox<String>('saved_schemes');
      await box.put(schemeId, schemeId);
    } catch (e) {
      debugPrint('Error saving scheme: $e');
    }
  }

  /// Remove saved scheme
  Future<void> removeSavedScheme(String schemeId) async {
    try {
      final box = await Hive.openBox<String>('saved_schemes');
      await box.delete(schemeId);
    } catch (e) {
      debugPrint('Error removing saved scheme: $e');
    }
  }

  /// Get all government schemes data
  List<GovernmentScheme> _getAllSchemes() {
    return [
      // PM Kisan
      GovernmentScheme(
        id: 'pm_kisan',
        name: 'PM-KISAN',
        nameLocal: 'प्रधानमंत्री किसान सन्मान निधी',
        category: SchemeCategory.incomeSupport,
        description:
            'Direct income support of ₹6,000 per year to eligible farmer families',
        descriptionLocal:
            'पात्र शेतकरी कुटुंबांना दरवर्षी ₹6,000 थेट आर्थिक मदत',
        benefitAmount: 6000,
        benefitType: 'Yearly cash transfer in 3 installments',
        benefitTypeLocal: '3 हप्त्यांमध्ये वार्षिक रोख हस्तांतरण',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records (7/12 or Khasra/Khatauni)',
          'Bank Account Details',
          'Ration Card (optional)',
        ],
        applicationProcess: [
          'Visit local CSC or Agriculture Department',
          'Submit Aadhaar and land documents',
          'Verification by Patwari/Talathi',
          'Approval by District Agriculture Officer',
        ],
        websiteUrl: 'https://pmkisan.gov.in',
        helplineNumber: '155261',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // PM Fasal Bima Yojana
      GovernmentScheme(
        id: 'pmfby',
        name: 'PM Fasal Bima Yojana',
        nameLocal: 'प्रधानमंत्री पीक विमा योजना',
        category: SchemeCategory.cropInsurance,
        description:
            'Crop insurance scheme providing coverage against crop loss due to natural calamities',
        descriptionLocal:
            'नैसर्गिक आपत्तींमुळे होणाऱ्या पीक नुकसानीसाठी विमा संरक्षण',
        benefitAmount: null,
        benefitType:
            'Insurance coverage - 2% premium for Kharif, 1.5% for Rabi',
        benefitTypeLocal: 'विमा संरक्षण - खरीपसाठी 2%, रबीसाठी 1.5% प्रीमियम',
        applicationDeadline: DateTime(2026, 7, 31),
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records',
          'Bank Passbook',
          'Sowing Certificate',
          'Previous Season Crop Details',
        ],
        applicationProcess: [
          'Visit bank or CSC center before sowing deadline',
          'Submit land and identity documents',
          'Pay premium amount (subsidized)',
          'Receive policy certificate',
        ],
        websiteUrl: 'https://pmfby.gov.in',
        helplineNumber: '1800-180-1551',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // Kisan Credit Card
      GovernmentScheme(
        id: 'kcc',
        name: 'Kisan Credit Card',
        nameLocal: 'किसान क्रेडिट कार्ड',
        category: SchemeCategory.credit,
        description:
            'Credit facility for farmers at subsidized interest rates for crop production and allied activities',
        descriptionLocal:
            'पीक उत्पादन आणि संलग्न कामांसाठी सवलतीच्या व्याजदराने कर्ज सुविधा',
        benefitAmount: null,
        benefitType:
            'Credit limit up to ₹3 lakh at 4% interest (with subvention)',
        benefitTypeLocal: '₹3 लाखपर्यंत 4% व्याजाने (सवलतीसह) कर्ज मर्यादा',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records (7/12)',
          'Passport size photos',
          'ID Proof',
          'Address Proof',
        ],
        applicationProcess: [
          'Apply at any bank branch',
          'Submit land ownership documents',
          'Bank verification of land records',
          'Credit assessment and sanction',
          'Card issuance within 15 days',
        ],
        websiteUrl: 'https://www.nabard.org/content.aspx?id=591',
        helplineNumber: '1800-180-1111',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // PM Krishi Sinchai Yojana
      GovernmentScheme(
        id: 'pmksy',
        name: 'PM Krishi Sinchai Yojana',
        nameLocal: 'प्रधानमंत्री कृषी सिंचाई योजना',
        category: SchemeCategory.irrigation,
        description:
            'Subsidy for micro-irrigation (drip and sprinkler) systems',
        descriptionLocal: 'सूक्ष्म सिंचन (ठिबक आणि तुषार) प्रणालींसाठी अनुदान',
        benefitAmount: null,
        benefitType: '55% subsidy for small farmers, 45% for others',
        benefitTypeLocal: 'छोट्या शेतकऱ्यांना 55%, इतरांना 45% अनुदान',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records',
          'Quotation from authorized supplier',
          'Bank Account Details',
          'Passport size photos',
        ],
        applicationProcess: [
          'Apply through DBT Agriculture portal or Krishi Bhavan',
          'Get quotation from empaneled vendor',
          'Submit documents for approval',
          'Post-approval, install system',
          'Get subsidy credited to bank account',
        ],
        websiteUrl: 'https://pmksy.gov.in',
        helplineNumber: '1800-180-1551',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // Soil Health Card
      GovernmentScheme(
        id: 'shc',
        name: 'Soil Health Card',
        nameLocal: 'मृदा आरोग्य कार्ड',
        category: SchemeCategory.soilHealth,
        description:
            'Free soil testing and personalized fertilizer recommendations',
        descriptionLocal: 'मोफत मातीची तपासणी आणि वैयक्तिक खत शिफारशी',
        benefitAmount: 0,
        benefitType: 'Free soil testing and recommendations',
        benefitTypeLocal: 'मोफत माती चाचणी आणि शिफारशी',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Details',
        ],
        applicationProcess: [
          'Contact Agriculture Department or Krishi Vigyan Kendra',
          'Collect soil sample as per guidelines',
          'Submit sample for testing',
          'Receive Soil Health Card with recommendations',
        ],
        websiteUrl: 'https://soilhealth.dac.gov.in',
        helplineNumber: '1800-180-1551',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // PM Kisan Maandhan Yojana
      GovernmentScheme(
        id: 'pmkmy',
        name: 'PM Kisan Maandhan Yojana',
        nameLocal: 'प्रधानमंत्री किसान मानधन योजना',
        category: SchemeCategory.pension,
        description:
            'Pension scheme for small and marginal farmers - ₹3,000/month after 60 years',
        descriptionLocal:
            'छोट्या आणि अल्पभूधारक शेतकऱ्यांसाठी पेन्शन - 60 वर्षांनंतर ₹3,000/महिना',
        benefitAmount: 3000,
        benefitType: 'Monthly pension after 60 years',
        benefitTypeLocal: '60 वर्षांनंतर मासिक पेन्शन',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records',
          'Age Proof',
          'Bank Account Details',
        ],
        applicationProcess: [
          'Visit CSC center with documents',
          'Register for the scheme',
          'Monthly contribution starts (₹55-200 based on age)',
          'Government matches equal contribution',
          'Pension starts at age 60',
        ],
        websiteUrl: 'https://pmkmy.gov.in',
        helplineNumber: '1800-267-6888',
        maxLandHolding: 2.0,
        forMarginalFarmersOnly: true,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // eNAM
      GovernmentScheme(
        id: 'enam',
        name: 'e-NAM',
        nameLocal: 'राष्ट्रीय कृषी बाजार',
        category: SchemeCategory.marketing,
        description:
            'Online trading platform for agricultural commodities across India',
        descriptionLocal:
            'संपूर्ण भारतात कृषी उत्पादनांसाठी ऑनलाइन व्यापार प्लेटफॉर्म',
        benefitAmount: 0,
        benefitType: 'Direct market access, better prices, online payment',
        benefitTypeLocal: 'थेट बाजार प्रवेश, चांगले भाव, ऑनलाइन पेमेंट',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Bank Account',
          'Mobile Number',
        ],
        applicationProcess: [
          'Register at nearest e-NAM mandi',
          'Get farmer ID',
          'Upload produce for auction',
          'Receive payment directly to bank',
        ],
        websiteUrl: 'https://enam.gov.in',
        helplineNumber: '1800-270-0224',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // Agricultural Infrastructure Fund
      GovernmentScheme(
        id: 'aif',
        name: 'Agriculture Infrastructure Fund',
        nameLocal: 'कृषी पायाभूत सुविधा निधी',
        category: SchemeCategory.infrastructure,
        description:
            'Credit facility for investment in post-harvest management infrastructure',
        descriptionLocal:
            'काढणीपश्चात व्यवस्थापन पायाभूत सुविधांसाठी कर्ज सुविधा',
        benefitAmount: null,
        benefitType:
            '3% interest subvention and credit guarantee up to ₹2 crore',
        benefitTypeLocal: '₹2 कोटीपर्यंत 3% व्याज सवलत आणि क्रेडिट गॅरंटी',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land/Premises Documents',
          'Project Report',
          'Bank Account Details',
          'GST Registration (if applicable)',
        ],
        applicationProcess: [
          'Register on AIF portal',
          'Submit project proposal',
          'Bank assessment and sanction',
          'Interest subvention auto-credited',
        ],
        websiteUrl: 'https://agriinfra.dac.gov.in',
        helplineNumber: '1800-11-4515',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // Paramparagat Krishi Vikas Yojana (Organic Farming)
      GovernmentScheme(
        id: 'pkvy',
        name: 'Paramparagat Krishi Vikas Yojana',
        nameLocal: 'परंपरागत कृषी विकास योजना',
        category: SchemeCategory.organicFarming,
        description: 'Support for organic farming clusters with certification',
        descriptionLocal: 'प्रमाणपत्रासह सेंद्रिय शेती क्लस्टर्ससाठी मदत',
        benefitAmount: 50000,
        benefitType: '₹50,000 per hectare over 3 years for organic farming',
        benefitTypeLocal: 'सेंद्रिय शेतीसाठी 3 वर्षांत प्रति हेक्टर ₹50,000',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records',
          'Farmer Group Registration',
          'Bank Account Details',
        ],
        applicationProcess: [
          'Form a group of 50+ farmers (minimum 50 acres)',
          'Apply through Agriculture Department',
          'Get training on organic practices',
          'Follow organic protocols for 3 years',
          'Get organic certification',
        ],
        websiteUrl: 'https://pgsindia-ncof.gov.in',
        helplineNumber: '1800-180-1551',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),

      // Sub-Mission on Agricultural Mechanization
      GovernmentScheme(
        id: 'smam',
        name: 'Sub-Mission on Agricultural Mechanization',
        nameLocal: 'कृषी यांत्रिकीकरण उप-मिशन',
        category: SchemeCategory.machinery,
        description:
            'Subsidy for purchase of agricultural machinery and equipment',
        descriptionLocal: 'कृषी यंत्रसामग्री आणि उपकरणे खरेदीसाठी अनुदान',
        benefitAmount: null,
        benefitType: '40-50% subsidy on farm machinery',
        benefitTypeLocal: 'शेती यंत्रसामग्रीवर 40-50% अनुदान',
        applicationDeadline: null,
        availableStates: ['All India'],
        requiredDocuments: [
          'Aadhaar Card',
          'Land Records',
          'Quotation from dealer',
          'Bank Account Details',
          'Caste Certificate (for higher subsidy)',
        ],
        applicationProcess: [
          'Apply online through state agriculture portal',
          'Select machinery and dealer',
          'Get approval from block officer',
          'Purchase and submit bills',
          'Receive subsidy in bank account',
        ],
        websiteUrl: 'https://agrimachinery.nic.in',
        helplineNumber: '1800-180-1551',
        maxLandHolding: null,
        forMarginalFarmersOnly: false,
        forSCSTOBCOnly: false,
        forWomenOnly: false,
        isActive: true,
      ),
    ];
  }

  /// Get schemes by category
  Future<List<GovernmentScheme>> getSchemesByCategory(
      SchemeCategory category) async {
    final schemes = await getAllSchemes();
    return schemes.where((s) => s.category == category).toList();
  }

  /// Search schemes by keyword
  Future<List<GovernmentScheme>> searchSchemes(String query) async {
    final schemes = await getAllSchemes();
    final lowerQuery = query.toLowerCase();

    return schemes.where((s) {
      return s.name.toLowerCase().contains(lowerQuery) ||
          s.nameLocal.contains(query) ||
          s.description.toLowerCase().contains(lowerQuery) ||
          s.descriptionLocal.contains(query);
    }).toList();
  }

  /// Get summary of all benefits farmer can receive
  Future<BenefitsSummary> calculateTotalBenefits(FarmerProfile profile) async {
    final eligibleSchemes = await getApplicableSchemes(
      state: profile.state,
      landHolding: profile.landHolding,
      crops: profile.crops,
      isMarginalFarmer: profile.isMarginalFarmer,
      isSCSTOBC: profile.isSCSTOBC,
      isWoman: profile.isWoman,
      age: profile.age,
    );

    double totalYearlyBenefit = 0;
    final benefits = <SchemeBenefit>[];

    for (final scheme in eligibleSchemes) {
      if (scheme.benefitAmount != null && scheme.benefitAmount! > 0) {
        totalYearlyBenefit += scheme.benefitAmount!;
        benefits.add(SchemeBenefit(
          schemeName: scheme.name,
          schemeNameLocal: scheme.nameLocal,
          amount: scheme.benefitAmount!,
          frequency: 'Yearly',
        ));
      }
    }

    return BenefitsSummary(
      totalYearlyBenefit: totalYearlyBenefit,
      eligibleSchemes: eligibleSchemes.length,
      benefits: benefits,
    );
  }

  void dispose() {
    _schemesController.close();
  }
}

// Data Classes

enum SchemeCategory {
  incomeSupport,
  cropInsurance,
  credit,
  irrigation,
  soilHealth,
  pension,
  marketing,
  infrastructure,
  organicFarming,
  machinery,
  training,
  other,
}

class GovernmentScheme {
  final String id;
  final String name;
  final String nameLocal;
  final SchemeCategory category;
  final String description;
  final String descriptionLocal;
  final double? benefitAmount;
  final String benefitType;
  final String benefitTypeLocal;
  final DateTime? applicationDeadline;
  final List<String> availableStates;
  final List<String> requiredDocuments;
  final List<String> applicationProcess;
  final String websiteUrl;
  final String helplineNumber;
  final double? maxLandHolding;
  final bool forMarginalFarmersOnly;
  final bool forSCSTOBCOnly;
  final bool forWomenOnly;
  final bool isActive;

  GovernmentScheme({
    required this.id,
    required this.name,
    required this.nameLocal,
    required this.category,
    required this.description,
    required this.descriptionLocal,
    this.benefitAmount,
    required this.benefitType,
    required this.benefitTypeLocal,
    this.applicationDeadline,
    required this.availableStates,
    required this.requiredDocuments,
    required this.applicationProcess,
    required this.websiteUrl,
    required this.helplineNumber,
    this.maxLandHolding,
    this.forMarginalFarmersOnly = false,
    this.forSCSTOBCOnly = false,
    this.forWomenOnly = false,
    this.isActive = true,
  });

  String get categoryName {
    switch (category) {
      case SchemeCategory.incomeSupport:
        return 'Income Support';
      case SchemeCategory.cropInsurance:
        return 'Crop Insurance';
      case SchemeCategory.credit:
        return 'Credit & Loans';
      case SchemeCategory.irrigation:
        return 'Irrigation';
      case SchemeCategory.soilHealth:
        return 'Soil Health';
      case SchemeCategory.pension:
        return 'Pension';
      case SchemeCategory.marketing:
        return 'Marketing';
      case SchemeCategory.infrastructure:
        return 'Infrastructure';
      case SchemeCategory.organicFarming:
        return 'Organic Farming';
      case SchemeCategory.machinery:
        return 'Farm Machinery';
      case SchemeCategory.training:
        return 'Training';
      case SchemeCategory.other:
        return 'Other';
    }
  }
}

class FarmerProfile {
  final String state;
  final double landHolding;
  final List<String> crops;
  final bool isMarginalFarmer;
  final bool isSCSTOBC;
  final bool isWoman;
  final int? age;

  FarmerProfile({
    required this.state,
    required this.landHolding,
    required this.crops,
    this.isMarginalFarmer = false,
    this.isSCSTOBC = false,
    this.isWoman = false,
    this.age,
  });

  factory FarmerProfile.fromLandHolding(double hectares, String state) {
    return FarmerProfile(
      state: state,
      landHolding: hectares,
      crops: [],
      isMarginalFarmer: hectares <= 1.0,
    );
  }
}

class EligibilityResult {
  final bool isEligible;
  final String reason;
  final String reasonLocal;
  final List<String>? nextSteps;
  final List<String>? requiredDocuments;

  EligibilityResult({
    required this.isEligible,
    required this.reason,
    required this.reasonLocal,
    this.nextSteps,
    this.requiredDocuments,
  });
}

class ApplicationStatus {
  final String applicationId;
  final String schemeId;
  final String status;
  final String statusLocal;
  final DateTime submittedDate;
  final DateTime lastUpdated;
  final String? remarks;
  final String? remarksLocal;

  ApplicationStatus({
    required this.applicationId,
    required this.schemeId,
    required this.status,
    required this.statusLocal,
    required this.submittedDate,
    required this.lastUpdated,
    this.remarks,
    this.remarksLocal,
  });
}

class BenefitsSummary {
  final double totalYearlyBenefit;
  final int eligibleSchemes;
  final List<SchemeBenefit> benefits;

  BenefitsSummary({
    required this.totalYearlyBenefit,
    required this.eligibleSchemes,
    required this.benefits,
  });
}

class SchemeBenefit {
  final String schemeName;
  final String schemeNameLocal;
  final double amount;
  final String frequency;

  SchemeBenefit({
    required this.schemeName,
    required this.schemeNameLocal,
    required this.amount,
    required this.frequency,
  });
}
