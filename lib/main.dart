/// KisanForge AI - Main Entry Point
/// India's First AI-Powered Farm Operating System
///
/// Targeting 140M+ Indian farmers with offline-first architecture,
/// voice interface in 12 Indian languages, and complete farm workflow
/// from soil-to-sale using Gemini Vision/Live APIs + Vertex AI.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// import 'core/config/app_config.dart'; // Unused for now
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/di/injection.dart';
import 'data/models/user.dart';
import 'data/models/farm.dart';
import 'data/models/crop_health.dart';
import 'data/models/market_listing.dart';
import 'data/models/advisor_alert.dart';
import 'data/models/loan_application.dart';
import 'data/models/sync_item.dart';
import 'data/models/geo_location.dart';

// New Feature Models
import 'data/models/community_post.dart';
import 'data/models/community_comment.dart';
import 'data/models/weather_alert.dart';
import 'data/models/crop_event.dart';
import 'data/models/knowledge_article.dart';
import 'data/models/inventory_item.dart';
import 'data/models/irrigation_schedule.dart';
import 'data/models/achievement.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Hive for offline storage
  await _initHive();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Run the app
  runApp(const ProviderScope(child: KisanForgeApp()));
}

/// Initialize Hive with all type adapters
Future<void> _initHive() async {
  try {
    await Hive.initFlutter();

    // Register existing type adapters safely
    _registerAdapterSafe(() => Hive.registerAdapter(UserAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(FarmAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(CropHealthAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(MarketListingAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(AdvisorAlertAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(LoanApplicationAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(SyncItemAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(GeoLocationAdapter()));
    
    // Register new feature type adapters
    _registerAdapterSafe(() => Hive.registerAdapter(CommunityPostAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(CommunityCommentAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(WeatherAlertAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(WeatherSeverityAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(WeatherAlertTypeAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(WeatherForecastAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(CropEventAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(CropEventTypeAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(CropEventStatusAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(CropEventPriorityAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(KnowledgeArticleAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(InventoryItemAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(InventoryCategoryAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(InventoryUsageAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(IrrigationScheduleAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(IrrigationTypeAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(IrrigationStatusAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(RecurrencePatternAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(AchievementAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(AchievementTierAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(AchievementCategoryAdapter()));
    _registerAdapterSafe(() => Hive.registerAdapter(FarmerLevelAdapter()));

    // Open boxes with error handling
    await _openBoxSafe<User>('users');
    await _openBoxSafe<Farm>('farms');
    await _openBoxSafe<CropHealth>('crop_health');
    await _openBoxSafe<MarketListing>('market_listings');
    await _openBoxSafe<AdvisorAlert>('advisor_alerts');
    await _openBoxSafe<LoanApplication>('loan_applications');
    await _openBoxSafe<SyncItem>('sync_queue');
    await _openBoxSafe<dynamic>('app_settings');
    
    // Open new feature boxes
    await _openBoxSafe<CommunityPost>('community_posts');
    await _openBoxSafe<CommunityComment>('community_comments');
    await _openBoxSafe<WeatherAlert>('weather_alerts');
    await _openBoxSafe<CropEvent>('crop_events');
    await _openBoxSafe<KnowledgeArticle>('knowledge_articles');
    await _openBoxSafe<InventoryItem>('inventory_items');
    await _openBoxSafe<IrrigationSchedule>('irrigation_schedules');
    await _openBoxSafe<Achievement>('achievements');
  } catch (e) {
    debugPrint('Hive initialization error: $e');
  }
}

/// Safely register a Hive adapter (ignores if already registered)
void _registerAdapterSafe(VoidCallback registerFn) {
  try {
    registerFn();
  } catch (e) {
    // Adapter already registered, ignore
  }
}

/// Safely open a Hive box
Future<void> _openBoxSafe<T>(String name) async {
  try {
    if (!Hive.isBoxOpen(name)) {
      await Hive.openBox<T>(name);
    }
  } catch (e) {
    debugPrint('Error opening box $name: $e');
  }
}

/// Main Application Widget
class KisanForgeApp extends ConsumerWidget {
  const KisanForgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'KisanForge AI',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,

      // Router configuration
      routerConfig: router,

      // Localization support for 12 Indian languages
      supportedLocales: const [
        Locale('en', 'IN'), // English (India)
        Locale('hi', 'IN'), // Hindi
        Locale('mr', 'IN'), // Marathi
        Locale('ta', 'IN'), // Tamil
        Locale('te', 'IN'), // Telugu
        Locale('kn', 'IN'), // Kannada
        Locale('ml', 'IN'), // Malayalam
        Locale('gu', 'IN'), // Gujarati
        Locale('bn', 'IN'), // Bengali
        Locale('pa', 'IN'), // Punjabi
        Locale('or', 'IN'), // Odia
        Locale('as', 'IN'), // Assamese
      ],
      locale: const Locale('en', 'IN'),

      // Builder for global error handling and connectivity
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: Stack(
            children: [
              child ?? const SizedBox.shrink(),
              // Global connectivity indicator
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ConnectivityBanner(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Connectivity Banner - shows when offline
class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In production, this would listen to connectivity state
    // For now, always show connected state
    final isOffline = ref.watch(connectivityProvider).when(
          data: (result) =>
              result.isEmpty || result.first == ConnectivityResult.none,
          loading: () => false,
          error: (_, __) => false,
        );

    if (!isOffline) return const SizedBox.shrink();

    return SafeArea(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4),
        color: AppTheme.warningOrange,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 16, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Offline Mode - Changes will sync when connected',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Splash Screen - Premium Modern Design
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _contentController;
  late AnimationController _shimmerController;
  late AnimationController _particleController;
  
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _titleSlide;
  late Animation<double> _titleOpacity;
  late Animation<double> _subtitleSlide;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _taglineOpacity;
  late Animation<double> _progressOpacity;
  late Animation<double> _shimmerPosition;

  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _initParticles();
    _initAnimations();
  }

  void _initParticles() {
    final random = DateTime.now().millisecondsSinceEpoch;
    for (int i = 0; i < 15; i++) {
      _particles.add(_Particle(
        x: ((random + i * 137) % 100) / 100,
        y: ((random + i * 293) % 100) / 100,
        size: 8 + ((random + i * 47) % 20).toDouble(),
        speed: 0.3 + ((random + i * 73) % 40) / 100,
        opacity: 0.1 + ((random + i * 31) % 30) / 100,
      ));
    }
  }

  void _initAnimations() {
    // Gradient animation - slow color shift
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Particle floating animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Main content staggered animations
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Shimmer effect
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _shimmerPosition = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Logo animations
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOut),
      ),
    );

    // Title animations
    _titleSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.2, 0.4, curve: Curves.easeOut),
      ),
    );

    // Subtitle animations
    _subtitleSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.35, 0.6, curve: Curves.easeOutCubic),
      ),
    );
    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.35, 0.55, curve: Curves.easeOut),
      ),
    );

    // Tagline animation
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.5, 0.7, curve: Curves.easeOut),
      ),
    );

    // Progress bar animation
    _progressOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.65, 0.85, curve: Curves.easeOut),
      ),
    );

    _contentController.forward();

    // Navigate after splash
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        // Navigate based on auth state
      }
    });
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _contentController.dispose();
    _shimmerController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_gradientController, _particleController]),
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    const Color(0xFF1B5E20),
                    const Color(0xFF2E7D32),
                    _gradientController.value,
                  )!,
                  Color.lerp(
                    const Color(0xFF2E7D32),
                    const Color(0xFF388E3C),
                    _gradientController.value,
                  )!,
                  Color.lerp(
                    const Color(0xFF1565C0),
                    const Color(0xFF1976D2),
                    _gradientController.value,
                  )!,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Floating particles
                ..._buildParticles(),
                
                // Main content
                child!,
              ],
            ),
          );
        },
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _contentController,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo with glassmorphism and shimmer
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: _buildLogo(),
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    // App Name with shimmer
                    Transform.translate(
                      offset: Offset(0, _titleSlide.value),
                      child: Opacity(
                        opacity: _titleOpacity.value,
                        child: _buildShimmerText(
                          'KisanForge AI',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Hindi subtitle
                    Transform.translate(
                      offset: Offset(0, _subtitleSlide.value),
                      child: Opacity(
                        opacity: _subtitleOpacity.value,
                        child: const Text(
                          'किसान फोर्ज AI',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Tagline badge
                    Opacity(
                      opacity: _taglineOpacity.value,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🇮🇳', style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            const Text(
                              "India's First AI Farm OS",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    
                    // Modern progress bar
                    Opacity(
                      opacity: _progressOpacity.value,
                      child: _buildProgressBar(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.1),
            blurRadius: 30,
            spreadRadius: -10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Glassmorphic background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
              ),
            ),
            // Logo image
            Image.asset(
              'assets/icons/launcher_icon.png',
              width: 150,
              height: 150,
              fit: BoxFit.cover,
            ),
            // Shimmer overlay
            AnimatedBuilder(
              animation: _shimmerPosition,
              builder: (context, _) {
                return Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(_shimmerPosition.value - 1, 0),
                        end: Alignment(_shimmerPosition.value, 0),
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerText(String text, TextStyle style) {
    return AnimatedBuilder(
      animation: _shimmerPosition,
      builder: (context, _) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(_shimmerPosition.value - 1, 0),
              end: Alignment(_shimmerPosition.value, 0),
              colors: const [
                Colors.white,
                Colors.white70,
                Colors.white,
              ],
            ).createShader(bounds);
          },
          child: Text(text, style: style),
        );
      },
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        const Text(
          'Loading...',
          style: TextStyle(
            color: Colors.white60,
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 180,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(2),
          ),
          child: AnimatedBuilder(
            animation: _contentController,
            builder: (context, _) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _contentController.value.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white70, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildParticles() {
    return _particles.map((particle) {
      final yOffset = (_particleController.value * particle.speed) % 1.0;
      final adjustedY = (particle.y - yOffset) % 1.0;
      
      return Positioned(
        left: particle.x * MediaQuery.of(context).size.width,
        top: adjustedY * MediaQuery.of(context).size.height,
        child: Opacity(
          opacity: particle.opacity,
          child: Container(
            width: particle.size,
            height: particle.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.3),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.2),
                  blurRadius: particle.size,
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

/// Onboarding Screen for first-time users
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
      icon: Icons.grass,
      title: 'Smart Crop Care',
      titleLocal: 'स्मार्ट पीक काळजी',
      description: 'AI-powered disease detection using just your phone camera',
      descriptionLocal: 'फक्त फोन कॅमेर्\u200dयाने AI द्वारे रोग ओळख',
    ),
    OnboardingPage(
      icon: Icons.record_voice_over,
      title: 'Voice Commands',
      titleLocal: 'आवाज आदेश',
      description: 'Speak in your language - Hindi, Marathi, Tamil & more',
      descriptionLocal: 'तुमच्या भाषेत बोला - हिंदी, मराठी, तमिळ आणि अधिक',
    ),
    OnboardingPage(
      icon: Icons.store,
      title: 'Direct Market Access',
      titleLocal: 'थेट बाजार प्रवेश',
      description: 'Sell crops directly, get best prices with AI predictions',
      descriptionLocal: 'थेट पीक विक्री, AI भाकितांसह सर्वोत्तम भाव',
    ),
    OnboardingPage(
      icon: Icons.cloud_off,
      title: 'Works Offline',
      titleLocal: 'ऑफलाइन काम करते',
      description: 'Full functionality even without internet connection',
      descriptionLocal: 'इंटरनेट कनेक्शनशिवाय पूर्ण कार्यक्षमता',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () {
                  // Skip to home
                },
                child: const Text('Skip'),
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            page.icon,
                            size: 56,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          page.title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          page.titleLocal,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppTheme.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          page.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          page.descriptionLocal,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppTheme.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppTheme.primaryGreen
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Next/Get Started button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentPage < _pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      // Complete onboarding
                    }
                  },
                  child: Text(
                    _currentPage < _pages.length - 1 ? 'Next' : 'Get Started',
                  ),
                ),
              ),
            ),
          ],
        ),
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

  OnboardingPage({
    required this.icon,
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
  });
}
