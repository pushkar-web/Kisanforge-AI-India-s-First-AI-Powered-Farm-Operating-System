/// KisanForge AI - Onboarding Screen
/// First-time user experience with app introduction

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      icon: Icons.agriculture,
      title: 'Smart Farming',
      titleLocal: 'स्मार्ट शेती',
      description:
          'AI-powered insights for your farm. Get personalized recommendations based on weather, soil, and crop conditions.',
      descriptionLocal:
          'तुमच्या शेतासाठी AI-संचालित अंतर्दृष्टी.',
      color: AppTheme.primaryGreen,
    ),
    OnboardingPage(
      icon: Icons.medical_services,
      title: 'Crop Doctor',
      titleLocal: 'पीक डॉक्टर',
      description:
          'Scan your crops to detect diseases instantly. Get treatment recommendations in your language.',
      descriptionLocal:
          'रोग तात्काळ शोधण्यासाठी तुमची पिके स्कॅन करा.',
      color: Colors.teal,
    ),
    OnboardingPage(
      icon: Icons.storefront,
      title: 'Direct Market Access',
      titleLocal: 'थेट बाजार प्रवेश',
      description:
          'Sell directly to buyers at better prices. Check real-time mandi prices.',
      descriptionLocal:
          'खरेदीदारांना थेट चांगल्या किमतीत विकरी.',
      color: AppTheme.harvestGold,
    ),
    OnboardingPage(
      icon: Icons.account_balance,
      title: 'Easy Finance',
      titleLocal: 'सुलभ वित्त',
      description:
          'Access loans, insurance, and government schemes easily.',
      descriptionLocal:
          'कर्ज, विमा आणि सरकारी योजना सहज मिळवा.',
      color: Colors.purple,
    ),
    OnboardingPage(
      icon: Icons.mic,
      title: 'Voice Assistant',
      titleLocal: 'व्हॉइस असिस्टंट',
      description:
          'Speak in your language to get help. Works offline too!',
      descriptionLocal:
          'मदत मिळवण्यासाठी तुमच्या भाषेत बोला.',
      color: AppTheme.sunOrange,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    markOnboardingComplete();
    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with skip button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.slate100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${_currentPage + 1} / ${_pages.length}',
                      style: TextStyle(
                        color: AppTheme.slate600,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _skipOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.slate500,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Skip', style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),

            // Page content - scrollable to prevent overflow
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index], isSmallScreen);
                },
              ),
            ),

            // Page indicators
            Padding(
              padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 8 : 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => _buildDot(index),
                ),
              ),
            ),

            // Action buttons - compact for small screens
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, isSmallScreen ? 16 : 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _pages[_currentPage].color,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _currentPage < _pages.length - 1 ? 'Continue' : 'Get Started',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page, bool isSmallScreen) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isSmallScreen ? 8 : 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon with gradient background - smaller on small screens
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
            decoration: BoxDecoration(
              color: page.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Container(
              padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
              decoration: BoxDecoration(
                color: page.color,
                shape: BoxShape.circle,
              ),
              child: Icon(
                page.icon,
                size: isSmallScreen ? 40 : 56,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: isSmallScreen ? 20 : 32),
          // Title
          Text(
            page.title,
            style: TextStyle(
              fontSize: isSmallScreen ? 22 : 26,
              fontWeight: FontWeight.bold,
              color: AppTheme.slate800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: page.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              page.titleLocal,
              style: TextStyle(
                fontSize: 13,
                color: page.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: isSmallScreen ? 16 : 24),
          // Description - simplified
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.slate50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  page.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.slate700,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  page.descriptionLocal,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.slate500,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    final isActive = _currentPage == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? _pages[_currentPage].color : AppTheme.slate200,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class OnboardingPage {
  final IconData icon;
  final String title;
  final String titleLocal;
  final String description;
  final String descriptionLocal;
  final Color color;

  OnboardingPage({
    required this.icon,
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
    required this.color,
  });
}
