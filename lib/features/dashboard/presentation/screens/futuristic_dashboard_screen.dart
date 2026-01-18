/// KisanForge AI - Futuristic Dashboard Screen
/// Advanced dashboard with cyber aesthetics and holographic elements

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/futuristic_theme.dart';
import '../../../../shared/widgets/sync_indicator.dart';
import '../../../../shared/widgets/futuristic/cyber_background.dart';
import '../../../../shared/widgets/futuristic/glass_container.dart';
import '../../../../shared/widgets/futuristic/holographic_card.dart';
import '../../../../shared/widgets/futuristic/cyber_stats.dart';
import '../../../../shared/widgets/futuristic/pulse_indicators.dart';
import '../providers/dashboard_provider.dart';

class FuturisticDashboardScreen extends ConsumerStatefulWidget {
  const FuturisticDashboardScreen({super.key});

  @override
  ConsumerState<FuturisticDashboardScreen> createState() =>
      _FuturisticDashboardScreenState();
}

class _FuturisticDashboardScreenState
    extends ConsumerState<FuturisticDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOutCubic,
    );

    _headerController.forward();

    // Load dashboard data
    Future.microtask(() {
      ref.read(dashboardProvider.notifier).loadDashboardData();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: FuturisticColors.darkBackground,
      body: CyberBackground(
        showParticles: true,
        showGrid: true,
        particleCount: 30,
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(dashboardProvider.notifier).loadDashboardData();
          },
          color: FuturisticColors.neonGreen,
          backgroundColor: FuturisticColors.darkCard,
          child: CustomScrollView(
            slivers: [
              // Futuristic App Bar
              _buildFuturisticAppBar(dashboardState),

              // Greeting and Status
              SliverToBoxAdapter(
                child: _buildGreetingSection(dashboardState),
              ),

              // Farm Selector
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildFuturisticFarmSelector(dashboardState),
                ),
              ),

              // Weather Card (Holographic)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildHolographicWeatherCard(dashboardState),
                ),
              ),

              // Cyber Stats Grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildCyberStatsGrid(dashboardState),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildFuturisticQuickActions(),
                ),
              ),

              // Crop Health Section
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  'Crop Health Analytics',
                  'पीक आरोग्य विश्लेषण',
                  icon: Icons.biotech,
                  color: FuturisticColors.cyberLeaf,
                  onViewAll: () => context.go('/crop-doctor'),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildCropHealthCards(dashboardState),
                ),
              ),

              // Yield Prediction Section
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  'Yield Forecast',
                  'उत्पादन अंदाज',
                  icon: Icons.analytics,
                  color: FuturisticColors.neonCyan,
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildYieldPrediction(dashboardState),
                ),
              ),

              // Today's Tasks
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  'Mission Control',
                  'आजची कामे',
                  icon: Icons.task_alt,
                  color: FuturisticColors.neonOrange,
                  onViewAll: () => context.go('/advisor'),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildMissionCards(dashboardState),
                ),
              ),

              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFuturisticFAB(),
    );
  }

  Widget _buildFuturisticAppBar(DashboardState state) {
    return SliverAppBar(
      expandedHeight: 100,
      floating: true,
      pinned: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    FuturisticColors.darkBackground.withOpacity(0.8),
                    FuturisticColors.darkSurface.withOpacity(0.6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border(
                  bottom: BorderSide(
                    color: FuturisticColors.neonGreen.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: AnimatedBuilder(
          animation: _headerAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - _headerAnimation.value)),
              child: Opacity(
                opacity: _headerAnimation.value,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: FuturisticGradients.primaryGlow,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: FuturisticShadows.neonGlow(
                          FuturisticColors.neonGreen,
                          intensity: 0.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/icons/launcher_icon.png',
                          width: 20,
                          height: 20,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KISANFORGE',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'AI FARM OS',
                          style: TextStyle(
                            fontSize: 10,
                            color: FuturisticColors.neonGreen,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        centerTitle: true,
      ),
      actions: [
        // Sync indicator
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: const SyncIndicator(),
        ),
        // Notifications
        _buildAppBarAction(
          icon: Icons.notifications_outlined,
          badge: '3',
          onPressed: () => context.push('/notifications'),
        ),
        // Profile
        _buildAppBarAction(
          icon: Icons.person_outline,
          onPressed: () => context.push('/profile'),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildAppBarAction({
    required IconData icon,
    String? badge,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: FuturisticColors.glassWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: FuturisticColors.glassBorder,
          ),
        ),
        child: badge != null
            ? Badge(
                label: Text(badge),
                backgroundColor: FuturisticColors.neonOrange,
                child: Icon(icon, color: Colors.white, size: 20),
              )
            : Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildGreetingSection(DashboardState state) {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetingIcon;

    if (hour < 12) {
      greeting = 'Good Morning';
      greetingIcon = Icons.wb_sunny;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      greetingIcon = Icons.wb_cloudy;
    } else {
      greeting = 'Good Evening';
      greetingIcon = Icons.nights_stay;
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      greetingIcon,
                      color: FuturisticColors.neonOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      greeting,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Farm Command Center',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Live status indicator
          CyberStatusBadge(
            label: 'ONLINE',
            icon: Icons.circle,
            color: FuturisticColors.statusHealthy,
          ),
        ],
      ),
    );
  }

  Widget _buildFuturisticFarmSelector(DashboardState state) {
    return GlassContainer(
      padding: const EdgeInsets.all(12),
      glowColor: FuturisticColors.neonCyan,
      glowIntensity: 0.15,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: FuturisticColors.neonCyan.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.location_on,
              color: FuturisticColors.neonCyan,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVE FARM',
                  style: TextStyle(
                    color: FuturisticColors.neonCyan,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Shinde Family Farm - Nashik',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down,
            color: Colors.white.withOpacity(0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildHolographicWeatherCard(DashboardState state) {
    return HolographicCard(
      borderWidth: 2,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              // Weather icon with glow
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      FuturisticColors.cyberSun.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Icon(
                  Icons.wb_sunny,
                  color: FuturisticColors.cyberSun,
                  size: 48,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '28°C',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w300,
                        fontFamily: 'RobotoMono',
                        shadows: [
                          Shadow(
                            color: FuturisticColors.neonCyan.withOpacity(0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Partly Cloudy',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              // Mini stats
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildMiniWeatherStat(Icons.water_drop, '65%', 'Humidity'),
                  const SizedBox(height: 8),
                  _buildMiniWeatherStat(Icons.air, '12 km/h', 'Wind'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Data flow indicator
          const DataFlowIndicator(
            color: FuturisticColors.neonCyan,
            height: 2,
          ),
          const SizedBox(height: 12),
          // Forecast mini
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildForecastDay('Mon', Icons.wb_sunny, '29°'),
              _buildForecastDay('Tue', Icons.cloud, '26°'),
              _buildForecastDay('Wed', Icons.thunderstorm, '24°'),
              _buildForecastDay('Thu', Icons.wb_sunny, '28°'),
              _buildForecastDay('Fri', Icons.wb_cloudy, '27°'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniWeatherStat(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: FuturisticColors.neonCyan, size: 14),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildForecastDay(String day, IconData icon, String temp) {
    return Column(
      children: [
        Text(
          day,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 18),
        const SizedBox(height: 4),
        Text(
          temp,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCyberStatsGrid(DashboardState state) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: [
        CyberStatCard(
          title: 'Total Area',
          titleLocal: 'एकूण क्षेत्र',
          value: state.totalAreaAcres,
          unit: 'acres',
          icon: Icons.landscape,
          color: FuturisticColors.neonGreen,
          isLoading: state.isLoading,
          previousValue: state.totalAreaAcres * 0.95,
        ),
        CyberStatCard(
          title: 'Active Crops',
          titleLocal: 'सध्याची पिके',
          value: state.activeCropsCount.toDouble(),
          unit: 'crops',
          icon: Icons.grass,
          color: FuturisticColors.cyberLeaf,
          isLoading: state.isLoading,
        ),
        CyberStatCard(
          title: 'Expected Yield',
          titleLocal: 'अपेक्षित उत्पादन',
          value: state.expectedYieldQuintal,
          unit: 'quintal',
          icon: Icons.trending_up,
          color: FuturisticColors.neonCyan,
          isLoading: state.isLoading,
          previousValue: state.expectedYieldQuintal * 0.9,
        ),
        CyberStatCard(
          title: 'Est. Revenue',
          titleLocal: 'अंदाजे उत्पन्न',
          value: state.estimatedRevenue,
          unit: '₹',
          icon: Icons.currency_rupee,
          color: FuturisticColors.neonOrange,
          isLoading: state.isLoading,
          previousValue: state.estimatedRevenue * 0.85,
        ),
      ],
    );
  }

  Widget _buildFuturisticQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QUICK ACTIONS',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildQuickActionCard(
              icon: Icons.camera_alt,
              label: 'Scan Crop',
              color: FuturisticColors.cyberLeaf,
              onTap: () => context.go('/crop-doctor'),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: _buildQuickActionCard(
              icon: Icons.show_chart,
              label: 'Prices',
              color: FuturisticColors.neonCyan,
              onTap: () => context.go('/market'),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: _buildQuickActionCard(
              icon: Icons.lightbulb,
              label: 'Advice',
              color: FuturisticColors.neonOrange,
              onTap: () => context.go('/advisor'),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: _buildQuickActionCard(
              icon: Icons.account_balance,
              label: 'Finance',
              color: FuturisticColors.neonPurple,
              onTap: () => context.go('/finance'),
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        glowColor: color,
        glowIntensity: 0.2,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String titleLocal, {
    required IconData icon,
    required Color color,
    VoidCallback? onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  titleLocal,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: color.withOpacity(0.5),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward, color: color, size: 14),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCropHealthCards(DashboardState state) {
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) {
          final crops = ['Wheat', 'Tomatoes', 'Onions'];
          final health = [0.92, 0.78, 0.85];
          final colors = [
            FuturisticColors.statusHealthy,
            FuturisticColors.statusWarning,
            FuturisticColors.statusHealthy,
          ];

          return Container(
            width: 140,
            margin: EdgeInsets.only(right: index < 2 ? 12 : 0),
            child: GlassContainer(
              glowColor: colors[index],
              glowIntensity: 0.15,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CyberProgressRing(
                    progress: health[index],
                    size: 70,
                    strokeWidth: 6,
                    color: colors[index],
                    center: Text(
                      '${(health[index] * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    crops[index],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    health[index] >= 0.8 ? 'Healthy' : 'Needs Attention',
                    style: TextStyle(
                      color: colors[index],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildYieldPrediction(DashboardState state) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      glowColor: FuturisticColors.neonCyan,
      glowIntensity: 0.15,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROJECTED YIELD',
                    style: TextStyle(
                      color: FuturisticColors.neonCyan,
                      fontSize: 10,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${state.expectedYieldQuintal.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'RobotoMono',
                          shadows: [
                            Shadow(
                              color: FuturisticColors.neonCyan.withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          'quintal',
                          style: TextStyle(
                            color: FuturisticColors.neonCyan,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              CyberProgressRing(
                progress: 0.72,
                size: 80,
                strokeWidth: 8,
                color: FuturisticColors.neonCyan,
                label: 'Growth',
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Simple bar chart representation
          Row(
            children: [
              _buildYieldBar('Week 1', 0.4, FuturisticColors.neonGreen),
              _buildYieldBar('Week 2', 0.6, FuturisticColors.neonGreen),
              _buildYieldBar('Week 3', 0.75, FuturisticColors.neonCyan),
              _buildYieldBar('Week 4', 0.85, FuturisticColors.neonCyan),
              _buildYieldBar('Est.', 1.0, FuturisticColors.neonPurple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildYieldBar(String label, double value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 60,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 60 * value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.3),
                      color,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: -2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionCards(DashboardState state) {
    final missions = [
      {'title': 'Apply Fertilizer', 'status': 'pending', 'time': '9:00 AM'},
      {'title': 'Check Irrigation', 'status': 'completed', 'time': '11:00 AM'},
      {'title': 'Pest Inspection', 'status': 'pending', 'time': '2:00 PM'},
    ];

    return Column(
      children: missions.map((mission) {
        final isCompleted = mission['status'] == 'completed';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            glowColor: isCompleted
                ? FuturisticColors.statusHealthy
                : FuturisticColors.neonOrange,
            glowIntensity: 0.1,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isCompleted
                            ? FuturisticColors.statusHealthy
                            : FuturisticColors.neonOrange)
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_circle : Icons.schedule,
                    color: isCompleted
                        ? FuturisticColors.statusHealthy
                        : FuturisticColors.neonOrange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mission['title']!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration:
                              isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      Text(
                        mission['time']!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                CyberStatusBadge(
                  label: isCompleted ? 'DONE' : 'PENDING',
                  color: isCompleted
                      ? FuturisticColors.statusHealthy
                      : FuturisticColors.neonOrange,
                  animate: !isCompleted,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFuturisticFAB() {
    return Container(
      decoration: BoxDecoration(
        gradient: FuturisticGradients.primaryGlow,
        borderRadius: BorderRadius.circular(20),
        boxShadow: FuturisticShadows.neonGlow(
          FuturisticColors.neonGreen,
          intensity: 0.8,
        ),
      ),
      child: FloatingActionButton.extended(
        onPressed: () {
          // Voice assistant
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: const PulseIcon(
          icon: Icons.mic,
          color: Colors.white,
          size: 24,
        ),
        label: const Text(
          'Ask Kisan AI',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
