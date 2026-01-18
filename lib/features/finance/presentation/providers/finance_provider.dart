/// KisanForge AI - Finance Provider
/// State management for financial services

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';

// Loan Product Model
class LoanProduct {
  final String id;
  final String name;
  final String nameLocal;
  final String description;
  final double interestRate;
  final double minAmount;
  final double maxAmount;
  final int maxTenureMonths;
  final IconData icon;
  final Color color;

  LoanProduct({
    required this.id,
    required this.name,
    required this.nameLocal,
    required this.description,
    required this.interestRate,
    required this.minAmount,
    required this.maxAmount,
    required this.maxTenureMonths,
    required this.icon,
    required this.color,
  });
}

// Active Loan Model
class ActiveLoan {
  final String id;
  final String loanType;
  final double principalAmount;
  final double outstandingAmount;
  final double emiAmount;
  final String nextDueDate;
  final int totalEmis;
  final int paidEmis;
  final double interestRate;

  ActiveLoan({
    required this.id,
    required this.loanType,
    required this.principalAmount,
    required this.outstandingAmount,
    required this.emiAmount,
    required this.nextDueDate,
    required this.totalEmis,
    required this.paidEmis,
    required this.interestRate,
  });
}

// Government Scheme Model
class GovtScheme {
  final String id;
  final String name;
  final String nameLocal;
  final String benefit;
  final String eligibility;
  final String lastDate;

  GovtScheme({
    required this.id,
    required this.name,
    required this.nameLocal,
    required this.benefit,
    required this.eligibility,
    required this.lastDate,
  });
}

// Finance State
class FinanceState {
  final bool isLoading;
  final String? error;
  final int creditScore;
  final int farmSizeScore;
  final int historyScore;
  final int marketScore;
  final double maxLoanAmount;
  final double interestRate;
  final int maxTenureMonths;
  final double processingFee;
  final List<LoanProduct> availableLoans;
  final List<ActiveLoan> activeLoans;
  final String insuranceStatus; // 'active', 'expired', 'not_enrolled'
  final List<GovtScheme> govtSchemes;

  const FinanceState({
    this.isLoading = false,
    this.error,
    this.creditScore = 0,
    this.farmSizeScore = 0,
    this.historyScore = 0,
    this.marketScore = 0,
    this.maxLoanAmount = 0,
    this.interestRate = 0,
    this.maxTenureMonths = 0,
    this.processingFee = 0,
    this.availableLoans = const [],
    this.activeLoans = const [],
    this.insuranceStatus = 'not_enrolled',
    this.govtSchemes = const [],
  });

  FinanceState copyWith({
    bool? isLoading,
    String? error,
    int? creditScore,
    int? farmSizeScore,
    int? historyScore,
    int? marketScore,
    double? maxLoanAmount,
    double? interestRate,
    int? maxTenureMonths,
    double? processingFee,
    List<LoanProduct>? availableLoans,
    List<ActiveLoan>? activeLoans,
    String? insuranceStatus,
    List<GovtScheme>? govtSchemes,
  }) {
    return FinanceState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      creditScore: creditScore ?? this.creditScore,
      farmSizeScore: farmSizeScore ?? this.farmSizeScore,
      historyScore: historyScore ?? this.historyScore,
      marketScore: marketScore ?? this.marketScore,
      maxLoanAmount: maxLoanAmount ?? this.maxLoanAmount,
      interestRate: interestRate ?? this.interestRate,
      maxTenureMonths: maxTenureMonths ?? this.maxTenureMonths,
      processingFee: processingFee ?? this.processingFee,
      availableLoans: availableLoans ?? this.availableLoans,
      activeLoans: activeLoans ?? this.activeLoans,
      insuranceStatus: insuranceStatus ?? this.insuranceStatus,
      govtSchemes: govtSchemes ?? this.govtSchemes,
    );
  }
}

class FinanceNotifier extends StateNotifier<FinanceState> {
  FinanceNotifier() : super(const FinanceState());

  Future<void> loadFinanceData() async {
    state = state.copyWith(isLoading: true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      state = state.copyWith(
        isLoading: false,
        creditScore: 720,
        farmSizeScore: 85,
        historyScore: 75,
        marketScore: 68,
        maxLoanAmount: 500000,
        interestRate: 7.5,
        maxTenureMonths: 36,
        processingFee: 1.0,
        availableLoans: _getMockLoanProducts(),
        activeLoans: _getMockActiveLoans(),
        insuranceStatus: 'active',
        govtSchemes: _getMockGovtSchemes(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> applyForLoan(
    String loanProductId,
    double amount,
    int tenure,
  ) async {
    state = state.copyWith(isLoading: true);

    try {
      await Future.delayed(const Duration(seconds: 2));
      // Process loan application
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  double calculateEMI(double principal, double rate, int months) {
    final monthlyRate = rate / 12 / 100;
    final emi =
        principal *
        monthlyRate *
        (1 + monthlyRate).toDouble() /
        ((1 + monthlyRate).toDouble() - 1);
    return emi;
  }

  List<LoanProduct> _getMockLoanProducts() {
    return [
      LoanProduct(
        id: 'kcc',
        name: 'Kisan Credit Card',
        nameLocal: 'किसान क्रेडिट कार्ड',
        description:
            'Flexible credit for seeds, fertilizers, and farming inputs. Interest subvention available.',
        interestRate: 4.0,
        minAmount: 10000,
        maxAmount: 300000,
        maxTenureMonths: 12,
        icon: Icons.credit_card,
        color: AppTheme.primaryGreen,
      ),
      LoanProduct(
        id: 'crop_loan',
        name: 'Crop Loan',
        nameLocal: 'पीक कर्ज',
        description:
            'Short-term loan for seasonal agricultural operations and crop production.',
        interestRate: 7.0,
        minAmount: 25000,
        maxAmount: 500000,
        maxTenureMonths: 18,
        icon: Icons.grass,
        color: AppTheme.harvestGold,
      ),
      LoanProduct(
        id: 'agri_term',
        name: 'Agri Term Loan',
        nameLocal: 'कृषी मुदत कर्ज',
        description:
            'For farm equipment, irrigation systems, and infrastructure development.',
        interestRate: 9.5,
        minAmount: 50000,
        maxAmount: 1000000,
        maxTenureMonths: 60,
        icon: Icons.agriculture,
        color: AppTheme.earthBrown,
      ),
      LoanProduct(
        id: 'dairy_loan',
        name: 'Dairy Finance',
        nameLocal: 'दुग्ध व्यवसाय कर्ज',
        description:
            'Loan for dairy farming, cattle purchase, and milk processing equipment.',
        interestRate: 8.5,
        minAmount: 30000,
        maxAmount: 500000,
        maxTenureMonths: 48,
        icon: Icons.pets,
        color: AppTheme.waterBlue,
      ),
    ];
  }

  List<ActiveLoan> _getMockActiveLoans() {
    return [
      ActiveLoan(
        id: 'loan_1',
        loanType: 'Kisan Credit Card',
        principalAmount: 150000,
        outstandingAmount: 85000,
        emiAmount: 13500,
        nextDueDate: '15 Feb 2025',
        totalEmis: 12,
        paidEmis: 5,
        interestRate: 4.0,
      ),
    ];
  }

  List<GovtScheme> _getMockGovtSchemes() {
    return [
      GovtScheme(
        id: 'pm_kisan',
        name: 'PM-KISAN',
        nameLocal: 'पीएम-किसान',
        benefit: '₹6,000/year direct benefit',
        eligibility: 'All land-holding farmers',
        lastDate: '31 Mar 2025',
      ),
      GovtScheme(
        id: 'soil_health',
        name: 'Soil Health Card Scheme',
        nameLocal: 'मृदा आरोग्य कार्ड',
        benefit: 'Free soil testing & recommendations',
        eligibility: 'All farmers',
        lastDate: 'Ongoing',
      ),
      GovtScheme(
        id: 'pmfby',
        name: 'PM Fasal Bima Yojana',
        nameLocal: 'पीएम फसल बीमा',
        benefit: 'Crop insurance at 2% premium',
        eligibility: 'All farmers with crop loans',
        lastDate: '31 Jul 2025',
      ),
      GovtScheme(
        id: 'subvention',
        name: 'Interest Subvention',
        nameLocal: 'व्याज सवलत',
        benefit: '2% interest subsidy on crop loans',
        eligibility: 'Farmers with timely repayment',
        lastDate: 'Ongoing',
      ),
    ];
  }
}

final financeProvider = StateNotifierProvider<FinanceNotifier, FinanceState>(
  (ref) => FinanceNotifier(),
);
