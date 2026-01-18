/// KisanForge AI - Weather Screen
/// Comprehensive weather forecast and alerts hub

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/weather_alert.dart';

/// Weather state provider
final weatherProvider = StateNotifierProvider<WeatherNotifier, WeatherState>((ref) {
  return WeatherNotifier();
});

class WeatherState {
  final bool isLoading;
  final double currentTemp;
  final double humidity;
  final double windSpeed;
  final String condition;
  final List<WeatherForecast> forecast;
  final List<WeatherAlert> alerts;

  const WeatherState({
    this.isLoading = false,
    this.currentTemp = 28,
    this.humidity = 65,
    this.windSpeed = 12,
    this.condition = 'Partly Cloudy',
    this.forecast = const [],
    this.alerts = const [],
  });

  WeatherState copyWith({
    bool? isLoading,
    double? currentTemp,
    double? humidity,
    double? windSpeed,
    String? condition,
    List<WeatherForecast>? forecast,
    List<WeatherAlert>? alerts,
  }) {
    return WeatherState(
      isLoading: isLoading ?? this.isLoading,
      currentTemp: currentTemp ?? this.currentTemp,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      condition: condition ?? this.condition,
      forecast: forecast ?? this.forecast,
      alerts: alerts ?? this.alerts,
    );
  }
}

class WeatherNotifier extends StateNotifier<WeatherState> {
  WeatherNotifier() : super(const WeatherState()) {
    loadWeather();
  }

  Future<void> loadWeather() async {
    state = state.copyWith(isLoading: true);
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock forecast data
    final forecast = List.generate(7, (i) {
      final date = DateTime.now().add(Duration(days: i));
      return WeatherForecast(
        date: date,
        tempMin: 22 + (i % 3).toDouble(),
        tempMax: 32 + (i % 4).toDouble(),
        humidity: 60 + (i * 3).toDouble(),
        windSpeed: 10 + (i * 2).toDouble(),
        condition: i % 3 == 0 ? 'Rainy' : (i % 2 == 0 ? 'Sunny' : 'Cloudy'),
        icon: i % 3 == 0 ? '🌧️' : (i % 2 == 0 ? '☀️' : '⛅'),
        rainProbability: i % 3 == 0 ? 80 : (i % 2 == 0 ? 10 : 30),
      );
    });

    // Mock alerts
    final alerts = [
      WeatherAlert(
        id: '1',
        title: 'Heavy Rain Expected',
        description: 'Heavy rainfall expected in the next 48 hours. Consider postponing pesticide spraying.',
        severity: WeatherSeverity.warning,
        alertType: WeatherAlertType.rain,
        startTime: DateTime.now().add(const Duration(hours: 12)),
        endTime: DateTime.now().add(const Duration(hours: 48)),
        recommendations: [
          'Postpone pesticide application',
          'Ensure proper drainage',
          'Harvest ready crops if possible',
        ],
        createdAt: DateTime.now(),
      ),
    ];

    state = state.copyWith(
      isLoading: false,
      forecast: forecast,
      alerts: alerts,
    );
  }
}

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weatherProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      body: RefreshIndicator(
        color: AppTheme.primaryGreen,
        onRefresh: () => ref.read(weatherProvider.notifier).loadWeather(),
        child: CustomScrollView(
          slivers: [
            // Weather Header
            SliverAppBar(
              expandedHeight: 280,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue[400]!,
                        Colors.blue[600]!,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.white70,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Nashik, Maharashtra',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${state.currentTemp.round()}',
                                style: const TextStyle(
                                  fontSize: 80,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                              const Text(
                                '°C',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white70,
                                ),
                              ),
                              const Spacer(),
                              const Text(
                                '⛅',
                                style: TextStyle(fontSize: 60),
                              ),
                            ],
                          ),
                          Text(
                            state.condition,
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _buildWeatherStat(
                                icon: Icons.water_drop_outlined,
                                label: 'Humidity',
                                value: '${state.humidity.round()}%',
                              ),
                              const SizedBox(width: 24),
                              _buildWeatherStat(
                                icon: Icons.air,
                                label: 'Wind',
                                value: '${state.windSpeed.round()} km/h',
                              ),
                              const SizedBox(width: 24),
                              _buildWeatherStat(
                                icon: Icons.umbrella_outlined,
                                label: 'Rain',
                                value: '20%',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Weather Alerts
            if (state.alerts.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Weather Alerts', 'हवामान सूचना'),
                      const SizedBox(height: 12),
                      ...state.alerts.map((alert) => _buildAlertCard(alert)),
                    ],
                  ),
                ),
              ),

            // 7-Day Forecast
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: _buildSectionTitle('7-Day Forecast', '७-दिवस अंदाज'),
              ),
            ),
            
            SliverToBoxAdapter(
              child: SizedBox(
                height: 195,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: state.forecast.length,
                  itemBuilder: (context, index) {
                    return _buildForecastCard(state.forecast[index], index == 0);
                  },
                ),
              ),
            ),

            // Farming Recommendations
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Farming Recommendations', 'शेती शिफारसी'),
                    const SizedBox(height: 12),
                    _buildRecommendationCard(
                      icon: '🌱',
                      title: 'Good time for sowing',
                      subtitle: 'Soil moisture is optimal',
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(height: 10),
                    _buildRecommendationCard(
                      icon: '💧',
                      title: 'Reduce irrigation',
                      subtitle: 'Rain expected in 2 days',
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 10),
                    _buildRecommendationCard(
                      icon: '🐛',
                      title: 'High pest risk',
                      subtitle: 'Humid conditions favor pests',
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String titleLocal) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 17,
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
    );
  }

  Widget _buildAlertCard(WeatherAlert alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                alert.alertType.icon,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppTheme.slate800,
                      ),
                    ),
                    Text(
                      '${DateFormat('MMM d, h:mm a').format(alert.startTime)} - ${DateFormat('MMM d').format(alert.endTime)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  alert.severity.displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alert.description,
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.slate700,
            ),
          ),
          if (alert.recommendations.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...alert.recommendations.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: AppTheme.primaryGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rec,
                      style: TextStyle(fontSize: 13, color: AppTheme.slate600),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildForecastCard(WeatherForecast forecast, bool isToday) {
    return Container(
      width: 100,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isToday ? AppTheme.primaryGreen : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isToday ? 'Today' : DateFormat('EEE').format(forecast.date),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: isToday ? Colors.white : AppTheme.slate600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            forecast.icon,
            style: const TextStyle(fontSize: 32),
          ),
          const SizedBox(height: 8),
          Text(
            '${forecast.tempMax.round()}°',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: isToday ? Colors.white : AppTheme.slate800,
            ),
          ),
          Text(
            '${forecast.tempMin.round()}°',
            style: TextStyle(
              fontSize: 14,
              color: isToday ? Colors.white70 : AppTheme.slate400,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.water_drop,
                size: 12,
                color: isToday ? Colors.white70 : Colors.blue[300],
              ),
              const SizedBox(width: 2),
              Text(
                '${forecast.rainProbability.round()}%',
                style: TextStyle(
                  fontSize: 11,
                  color: isToday ? Colors.white70 : AppTheme.slate500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard({
    required String icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.slate800,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.slate500,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppTheme.slate400),
        ],
      ),
    );
  }
}
