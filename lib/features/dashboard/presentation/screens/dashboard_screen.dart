/// KisanForge AI - Dashboard Screen
/// Main farm dashboard with yield, cashflow, and health metrics

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/voice_fab.dart';
import '../../../../shared/widgets/sync_indicator.dart';
import '../../../../shared/widgets/farm_selector.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/crop_health_summary.dart';
import '../widgets/weather_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/yield_chart.dart';
import '../widgets/recent_alerts.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load dashboard data
    Future.microtask(() {
      ref.read(dashboardProvider.notifier).loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      body: RefreshIndicator(
        color: AppTheme.primaryGreen,
        onRefresh: () async {
          await ref.read(dashboardProvider.notifier).loadDashboardData();
        },
        child: CustomScrollView(
          slivers: [
            // Modern App Bar
            SliverAppBar(
              expandedHeight: 140,
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              leading: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: IconButton(
                  onPressed: () {
                    appShellScaffoldKey.currentState?.openDrawer();
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.menu_rounded, color: Colors.white, size: 22),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryGreen.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      child: Row(
                        children: [
                          const SizedBox(width: 40), // Space for menu button
                          // Logo and title
                          const AppLogo(
                            size: 46,
                            showBackground: true,
                            backgroundColor: Color(0x33FFFFFF),
                            iconColor: Colors.white,
                            borderRadius: 14,
                          ),
                          const SizedBox(width: 14),
                          const Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KisanForge AI',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'Smart Farming Dashboard',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                // Sync indicator
                const SyncIndicator(),
                // AI Chat
                _buildAppBarButton(
                  icon: Icons.smart_toy_outlined,
                  onTap: () => context.push('/chat'),
                ),
                // Notifications
                Stack(
                  children: [
                    _buildAppBarButton(
                      icon: Icons.notifications_outlined,
                      onTap: () => context.push('/notifications'),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.errorRed,
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Profile
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.person_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Farm Selector
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FarmSelector(
                  selectedFarmId: dashboardState.selectedFarmId,
                  onFarmSelected: (farmId) {
                    ref.read(dashboardProvider.notifier).selectFarm(farmId);
                  },
                ),
              ),
            ),

            // Weather Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: WeatherCard(
                  weather: dashboardState.currentWeather,
                  isLoading: dashboardState.isLoading,
                ),
              ),
            ),

            // Quick Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildStatsGrid(dashboardState),
              ),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: QuickActions(
                  onScanCrop: () => context.go('/crop-doctor'),
                  onCheckPrices: () => context.go('/market'),
                  onGetAdvice: () => context.go('/advisor'),
                  onApplyLoan: () => context.go('/finance'),
                  onAIChat: () => context.push('/chat'),
                ),
              ),
            ),

            // Section Title - Crop Health
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                context,
                'Crop Health',
                'पीक आरोग्य',
                onViewAll: () => context.go('/crop-doctor'),
              ),
            ),

            // Crop Health Summary
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CropHealthSummary(
                  healthRecords: dashboardState.recentCropHealth,
                  isLoading: dashboardState.isLoading,
                  onViewDetails: (id) =>
                      context.push('/crop-doctor/result/$id'),
                ),
              ),
            ),

            // Section Title - Yield Prediction
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                context,
                'Yield Forecast',
                'उत्पादन अंदाज',
              ),
            ),

            // Yield Chart
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: YieldChart(
                  predictions: dashboardState.yieldPredictions,
                  isLoading: dashboardState.isLoading,
                ),
              ),
            ),

            // Section Title - Recent Alerts
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                context,
                'Today\'s Tasks',
                'आजची कामे',
                onViewAll: () => context.go('/advisor'),
              ),
            ),

            // Recent Alerts
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: RecentAlerts(
                  alerts: dashboardState.todayAlerts,
                  isLoading: dashboardState.isLoading,
                  onAlertTap: (alert) {
                    // Handle alert tap
                  },
                  onMarkComplete: (alertId) {
                    ref
                        .read(dashboardProvider.notifier)
                        .markAlertComplete(alertId);
                  },
                ),
              ),
            ),

            // Bottom padding for FAB
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: const VoiceFAB(),
    );
  }

  Widget _buildStatsGrid(DashboardState state) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        DashboardStatCard(
          title: 'Total Area',
          titleLocal: 'एकूण क्षेत्र',
          value: '${state.totalAreaAcres.toStringAsFixed(1)}',
          unit: 'acres',
          icon: Icons.landscape,
          color: AppTheme.primaryGreen,
          isLoading: state.isLoading,
        ),
        DashboardStatCard(
          title: 'Active Crops',
          titleLocal: 'सध्याची पिके',
          value: '${state.activeCropsCount}',
          unit: 'crops',
          icon: Icons.grass,
          color: AppTheme.harvestGold,
          isLoading: state.isLoading,
        ),
        DashboardStatCard(
          title: 'Expected Yield',
          titleLocal: 'अपेक्षित उत्पादन',
          value: '${state.expectedYieldQuintal.toStringAsFixed(0)}',
          unit: 'quintal',
          icon: Icons.trending_up,
          color: AppTheme.sunOrange,
          isLoading: state.isLoading,
        ),
        DashboardStatCard(
          title: 'Est. Revenue',
          titleLocal: 'अंदाजे उत्पन्न',
          value: '₹${_formatCurrency(state.estimatedRevenue)}',
          unit: '',
          icon: Icons.currency_rupee,
          color: const Color(0xFF059669),
          isLoading: state.isLoading,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
    String titleLocal, {
    VoidCallback? onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.slate800,
                    ),
                  ),
                  Text(
                    titleLocal,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.slate500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (onViewAll != null)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View All',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppBarButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}
