/// KisanForge AI - Smart Farm Dashboard Widgets
/// Interactive widgets showing real-time farm metrics and AI insights

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/data/realtime_farm_data_service.dart';
import '../../services/weather/weather_service.dart';
import '../../services/soil/soil_monitoring_service.dart';
import '../../services/market/market_intelligence_service.dart';
import '../../data/models/advisor_alert.dart';

/// Weather Widget with forecasts
class WeatherDashboardWidget extends ConsumerStatefulWidget {
  final double? latitude;
  final double? longitude;

  const WeatherDashboardWidget({
    super.key,
    this.latitude,
    this.longitude,
  });

  @override
  ConsumerState<WeatherDashboardWidget> createState() =>
      _WeatherDashboardWidgetState();
}

class _WeatherDashboardWidgetState
    extends ConsumerState<WeatherDashboardWidget> {
  WeatherData? _currentWeather;
  List<WeatherData> _forecast = [];
  List<AgriWeatherAlert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    final service = WeatherService();
    final lat = widget.latitude ?? 19.0760;
    final lon = widget.longitude ?? 72.8777;

    final current =
        await service.getCurrentWeather(latitude: lat, longitude: lon);
    final forecast =
        await service.getWeatherForecast(latitude: lat, longitude: lon);
    final alerts = await service.getAgriAlerts(latitude: lat, longitude: lon);

    if (mounted) {
      setState(() {
        _currentWeather = current;
        _forecast = forecast;
        _alerts = alerts;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingCard();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade400,
              Colors.blue.shade700,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🌤️ Weather',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _loadWeatherData();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Current weather
            if (_currentWeather != null) ...[
              Row(
                children: [
                  Text(
                    '${_currentWeather!.temperature.toStringAsFixed(0)}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentWeather!.condition,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Humidity: ${_currentWeather!.humidity.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Wind: ${_currentWeather!.windSpeed?.toStringAsFixed(0) ?? "N/A"} km/h',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 3-day forecast
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _forecast.take(5).length,
                  itemBuilder: (context, index) {
                    final day = _forecast[index];
                    return Container(
                      width: 70,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            index == 0
                                ? 'Today'
                                : _getDayName(day.forecastDate),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _getWeatherIcon(day.iconCode ?? 'sunny'),
                          const SizedBox(height: 4),
                          Text(
                            '${day.maxTemp?.toStringAsFixed(0)}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],

            // Alerts
            if (_alerts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _alerts.first.severity == Severity.critical
                      ? Colors.red.withOpacity(0.3)
                      : Colors.orange.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _alerts.first.title,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.blue.shade400, Colors.blue.shade700],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );
  }

  String _getDayName(DateTime? date) {
    if (date == null) return '';
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  Widget _getWeatherIcon(String code) {
    IconData icon;
    switch (code) {
      case 'sunny':
        icon = Icons.wb_sunny;
        break;
      case 'partly_cloudy':
        icon = Icons.cloud;
        break;
      case 'rainy':
        icon = Icons.water_drop;
        break;
      case 'thunderstorm':
        icon = Icons.flash_on;
        break;
      default:
        icon = Icons.cloud;
    }
    return Icon(icon, color: Colors.white, size: 22);
  }
}

/// Soil Health Widget
class SoilHealthWidget extends StatefulWidget {
  final String farmId;

  const SoilHealthWidget({
    super.key,
    required this.farmId,
  });

  @override
  State<SoilHealthWidget> createState() => _SoilHealthWidgetState();
}

class _SoilHealthWidgetState extends State<SoilHealthWidget> {
  SoilHealthStatus? _status;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSoilData();
  }

  Future<void> _loadSoilData() async {
    final service = SoilMonitoringService();
    final status = await service.getSoilHealthStatus(widget.farmId);
    if (mounted) {
      setState(() {
        _status = status;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingCard();
    }

    final hasData = _status?.hasData ?? false;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.brown.shade400,
              Colors.brown.shade700,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🌱 Soil Health',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _loadSoilData();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!hasData) ...[
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.sensors_off, color: Colors.white54, size: 40),
                    SizedBox(height: 8),
                    Text(
                      'No soil data available',
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Connect sensor or add manual reading',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Health score
              Row(
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: Stack(
                      children: [
                        CircularProgressIndicator(
                          value: _status!.healthScore,
                          strokeWidth: 8,
                          backgroundColor: Colors.white24,
                          valueColor: AlwaysStoppedAnimation(
                            _getHealthColor(_status!.healthScore),
                          ),
                        ),
                        Center(
                          child: Text(
                            '${(_status!.healthScore * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMetricRow('Moisture',
                            '${_status!.currentReading?.moisture.toStringAsFixed(0)}%'),
                        if (_status!.currentReading?.ph != null)
                          _buildMetricRow('pH',
                              _status!.currentReading!.ph!.toStringAsFixed(1)),
                        if (_status!.currentReading?.nitrogen != null)
                          _buildMetricRow('N',
                              '${_status!.currentReading!.nitrogen!.toStringAsFixed(0)} kg/ha'),
                      ],
                    ),
                  ),
                ],
              ),

              // Issues
              if (_status!.issues.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _status!.issues.first,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.brown.shade400, Colors.brown.shade700],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style:
                TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Color _getHealthColor(double score) {
    if (score >= 0.7) return Colors.green;
    if (score >= 0.5) return Colors.orange;
    return Colors.red;
  }
}

/// Market Prices Widget
class MarketPricesWidget extends StatefulWidget {
  final List<String> crops;

  const MarketPricesWidget({
    super.key,
    this.crops = const ['Wheat', 'Rice', 'Cotton'],
  });

  @override
  State<MarketPricesWidget> createState() => _MarketPricesWidgetState();
}

class _MarketPricesWidgetState extends State<MarketPricesWidget> {
  Map<String, MarketPriceData> _prices = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    final dataService = RealtimeFarmDataService();
    final snapshot = await dataService.getFarmDataSnapshot();
    if (mounted) {
      setState(() {
        _prices = snapshot.cropPrices;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingCard();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green.shade400,
              Colors.green.shade700,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '💰 Market Prices',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _loadPrices();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_prices.isEmpty) ...[
              const Center(
                child: Text(
                  'No price data available',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ] else ...[
              ..._prices.entries.take(4).map((entry) {
                final trend = entry.value.trend.trend;
                final trendIcon = trend == PriceTrend.stronglyBullish
                    ? Icons.trending_up
                    : trend == PriceTrend.stronglyBearish
                        ? Icons.trending_down
                        : Icons.trending_flat;
                final trendColor = trend == PriceTrend.stronglyBullish
                    ? Colors.lightGreenAccent
                    : trend == PriceTrend.stronglyBearish
                        ? Colors.redAccent
                        : Colors.white70;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
                        ),
                      ),
                      Text(
                        '₹${entry.value.currentPrice?.modalPrice.toStringAsFixed(0) ?? "N/A"}/q',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(trendIcon, color: trendColor, size: 20),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.green.shade400, Colors.green.shade700],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );
  }
}

/// Farm Health Score Widget
class FarmHealthWidget extends StatefulWidget {
  const FarmHealthWidget({super.key});

  @override
  State<FarmHealthWidget> createState() => _FarmHealthWidgetState();
}

class _FarmHealthWidgetState extends State<FarmHealthWidget> {
  double _healthScore = 0.75;
  List<FarmInsight> _insights = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final service = RealtimeFarmDataService();
    final snapshot = await service.getFarmDataSnapshot();
    if (mounted) {
      setState(() {
        _healthScore = snapshot.farmHealthScore;
        _insights = snapshot.insights;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingCard();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📊 Farm Health',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getHealthColor(_healthScore).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(_healthScore * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: _getHealthColor(_healthScore),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _healthScore,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                valueColor:
                    AlwaysStoppedAnimation(_getHealthColor(_healthScore)),
              ),
            ),
            const SizedBox(height: 16),

            // Insights
            if (_insights.isNotEmpty) ...[
              const Text(
                'AI Insights',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              ..._insights.take(3).map((insight) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _getInsightIcon(insight.type),
                        size: 16,
                        color: _getInsightColor(insight.type),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          insight.title,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        height: 180,
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Color _getHealthColor(double score) {
    if (score >= 0.7) return Colors.green;
    if (score >= 0.5) return Colors.orange;
    return Colors.red;
  }

  IconData _getInsightIcon(InsightType type) {
    switch (type) {
      case InsightType.warning:
        return Icons.warning;
      case InsightType.alert:
        return Icons.error_outline;
      case InsightType.opportunity:
        return Icons.lightbulb;
      case InsightType.action:
        return Icons.check_circle_outline;
      default:
        return Icons.info_outline;
    }
  }

  Color _getInsightColor(InsightType type) {
    switch (type) {
      case InsightType.warning:
        return Colors.orange;
      case InsightType.alert:
        return Colors.red;
      case InsightType.opportunity:
        return Colors.green;
      case InsightType.action:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}

/// Quick Actions Widget
class QuickActionsWidget extends StatelessWidget {
  final Function(String)? onActionTap;

  const QuickActionsWidget({
    super.key,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '⚡ Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildActionChip(context, '📸 Scan Crop', 'scan_crop'),
                _buildActionChip(context, '🤖 Ask AI', 'ask_ai'),
                _buildActionChip(context, '💧 Irrigation', 'irrigation'),
                _buildActionChip(context, '📊 Analytics', 'analytics'),
                _buildActionChip(context, '🏦 Schemes', 'schemes'),
                _buildActionChip(context, '📞 Expert', 'expert'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip(BuildContext context, String label, String action) {
    return ActionChip(
      label: Text(label),
      onPressed: () => onActionTap?.call(action),
      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side:
            BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.3)),
      ),
    );
  }
}

/// Today's Tasks Widget
class TodayTasksWidget extends StatefulWidget {
  const TodayTasksWidget({super.key});

  @override
  State<TodayTasksWidget> createState() => _TodayTasksWidgetState();
}

class _TodayTasksWidgetState extends State<TodayTasksWidget> {
  List<FarmTask> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateTasks();
  }

  Future<void> _generateTasks() async {
    // Generate tasks based on conditions
    final dataService = RealtimeFarmDataService();
    final snapshot = await dataService.getFarmDataSnapshot();

    final tasks = <FarmTask>[];

    // Weather-based tasks
    if (snapshot.currentWeather != null) {
      final temp = snapshot.currentWeather!.temperature;
      final rain = snapshot.currentWeather!.rainfall ?? 0;

      if (temp > 35 && rain < 5) {
        tasks.add(FarmTask(
          id: '1',
          title: 'Check irrigation',
          subtitle: 'High temperature today',
          icon: Icons.water_drop,
          priority: TaskPriority.high,
        ));
      }
      if (rain < 5 && temp < 32) {
        tasks.add(FarmTask(
          id: '2',
          title: 'Spray pesticides',
          subtitle: 'Good weather conditions',
          icon: Icons.bug_report,
          priority: TaskPriority.medium,
        ));
      }
    }

    // Market tasks
    for (final entry in snapshot.cropPrices.entries) {
      if (entry.value.trend.trend == PriceTrend.stronglyBullish) {
        tasks.add(FarmTask(
          id: '3',
          title: 'Check ${entry.key} prices',
          subtitle: 'Prices are rising',
          icon: Icons.trending_up,
          priority: TaskPriority.medium,
        ));
        break;
      }
    }

    // Default tasks
    if (tasks.isEmpty) {
      tasks.addAll([
        FarmTask(
          id: '4',
          title: 'Monitor crop health',
          subtitle: 'Regular inspection',
          icon: Icons.visibility,
          priority: TaskPriority.low,
        ),
        FarmTask(
          id: '5',
          title: 'Check weather forecast',
          subtitle: 'Plan for tomorrow',
          icon: Icons.cloud,
          priority: TaskPriority.low,
        ),
      ]);
    }

    if (mounted) {
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '✅ Today\'s Tasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._tasks.take(4).map((task) => _buildTaskItem(task)),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(FarmTask task) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _getPriorityColor(task.priority).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          task.icon,
          color: _getPriorityColor(task.priority),
          size: 20,
        ),
      ),
      title: Text(
        task.title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        task.subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: Checkbox(
        value: task.isCompleted,
        onChanged: (value) {
          setState(() {
            task.isCompleted = value ?? false;
          });
        },
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.blue;
    }
  }
}

// Supporting classes
class FarmTask {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final TaskPriority priority;
  bool isCompleted;

  FarmTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.priority = TaskPriority.low,
    this.isCompleted = false,
  });
}

enum TaskPriority { high, medium, low }
