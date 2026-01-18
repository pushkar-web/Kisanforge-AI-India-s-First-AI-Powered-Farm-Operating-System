/// KisanForge AI - Daily Advisor Screen
/// Personalized farming advice based on weather, crop stage, and AI predictions

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/voice_fab.dart';
import '../providers/advisor_provider.dart';

class AdvisorScreen extends ConsumerStatefulWidget {
  const AdvisorScreen({super.key});

  @override
  ConsumerState<AdvisorScreen> createState() => _AdvisorScreenState();
}

class _AdvisorScreenState extends ConsumerState<AdvisorScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(advisorProvider.notifier).loadAdvisory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(advisorProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              'Daily Advisor',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'दैनिक सल्लागार',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: AppTheme.slate100,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.history, color: AppTheme.slate600),
              onPressed: () {
                // Show history
              },
              tooltip: 'History',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppTheme.slate100,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.settings_outlined, color: AppTheme.slate600),
              onPressed: () {
                // Advisory settings
              },
              tooltip: 'Settings',
            ),
          ),
        ],
      ),
      body: state.isLoading
          ? Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : RefreshIndicator(
              color: AppTheme.primaryGreen,
              onRefresh: () async {
                await ref.read(advisorProvider.notifier).loadAdvisory();
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Weather Alert Banner (if any)
                    if (state.weatherAlert != null)
                      _buildWeatherAlert(state.weatherAlert!),

                    // Good Morning Greeting
                    _buildGreetingCard(state),

                    const SizedBox(height: 20),

                    // Today's Priority Tasks
                    _buildSectionHeader(
                      'Today\'s Tasks',
                      'आजचे कामे',
                      Icons.check_circle,
                    ),
                    const SizedBox(height: 12),
                    ...state.todayTasks.map((task) => _buildTaskCard(task)),

                    const SizedBox(height: 24),

                    // Weather Forecast
                    _buildSectionHeader(
                      '7-Day Weather',
                      '७ दिवसांचे हवामान',
                      Icons.wb_sunny,
                    ),
                    const SizedBox(height: 12),
                    _buildWeatherForecast(state.weatherForecast),

                    const SizedBox(height: 24),

                    // Crop Stage Advice
                    _buildSectionHeader('Crop Care', 'पीक काळजी', Icons.eco),
                    const SizedBox(height: 12),
                    ...state.cropAdvice.map(
                      (advice) => _buildCropAdviceCard(advice),
                    ),

                    const SizedBox(height: 24),

                    // Irrigation Schedule
                    _buildSectionHeader(
                      'Irrigation Schedule',
                      'सिंचन वेळापत्रक',
                      Icons.water_drop,
                    ),
                    const SizedBox(height: 12),
                    _buildIrrigationCard(state.irrigationAdvice),

                    const SizedBox(height: 24),

                    // Pest & Disease Alerts
                    _buildSectionHeader(
                      'Pest Alerts',
                      'कीड सूचना',
                      Icons.bug_report,
                    ),
                    const SizedBox(height: 12),
                    ...state.pestAlerts.map(
                      (alert) => _buildPestAlertCard(alert),
                    ),

                    const SizedBox(height: 24),

                    // Market Tips
                    _buildSectionHeader(
                      'Market Tips',
                      'बाजार टिप्स',
                      Icons.trending_up,
                    ),
                    const SizedBox(height: 12),
                    _buildMarketTipsCard(state.marketTips),

                    const SizedBox(height: 100), // FAB space
                  ],
                ),
              ),
            ),
      floatingActionButton: const VoiceFAB(),
    );
  }

  Widget _buildWeatherAlert(WeatherAlert alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: alert.severity == 'high'
            ? AppTheme.errorRed.withOpacity(0.1)
            : AppTheme.warningOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: alert.severity == 'high'
              ? AppTheme.errorRed
              : AppTheme.warningOrange,
        ),
      ),
      child: Row(
        children: [
          Icon(
            alert.severity == 'high' ? Icons.warning_amber : Icons.info_outline,
            color: alert.severity == 'high'
                ? AppTheme.errorRed
                : AppTheme.warningOrange,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (alert.messageLocal != null)
                  Text(
                    alert.messageLocal!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingCard(AdvisorState state) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';
    final greetingLocal = hour < 12
        ? 'शुभ सकाळ'
        : hour < 17
            ? 'शुभ दुपार'
            : 'शुभ संध्याकाळ';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting! 👋',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    greetingLocal,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.thermostat, color: Colors.white, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${state.currentTemp}°C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Tip of the Day',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.dailyTip,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String titleLocal, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryGreen, size: 24),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              titleLocal,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTaskCard(FarmTask task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getTaskColor(task.priority).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getTaskIcon(task.type),
            color: _getTaskColor(task.priority),
          ),
        ),
        title: Text(task.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.titleLocal, style: const TextStyle(fontSize: 12)),
            if (task.scheduledTime != null)
              Text(
                'Best time: ${task.scheduledTime}',
                style: TextStyle(color: AppTheme.primaryGreen, fontSize: 11),
              ),
          ],
        ),
        trailing: task.isCompleted
            ? const Icon(Icons.check_circle, color: AppTheme.successGreen)
            : Checkbox(
                value: task.isCompleted,
                onChanged: (value) {
                  ref.read(advisorProvider.notifier).toggleTask(task.id);
                },
              ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildWeatherForecast(List<DayForecast> forecast) {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: forecast.length,
        itemBuilder: (context, index) {
          final day = forecast[index];
          final isToday = index == 0;

          return Container(
            width: 80,
            margin: EdgeInsets.only(right: index < forecast.length - 1 ? 8 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: isToday ? AppTheme.primaryGreen : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isToday ? AppTheme.primaryGreen : Colors.grey.shade200,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  day.dayName,
                  style: TextStyle(
                    color: isToday ? Colors.white : AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  _getWeatherIcon(day.condition),
                  color: isToday ? Colors.white : AppTheme.harvestGold,
                  size: 24,
                ),
                Text(
                  '${day.high}°/${day.low}°',
                  style: TextStyle(
                    color: isToday ? Colors.white : AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                if (day.rainChance > 0)
                  Text(
                    '🌧${day.rainChance}%',
                    style: TextStyle(
                      color: isToday ? Colors.white70 : AppTheme.waterBlue,
                      fontSize: 9,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCropAdviceCard(CropAdvice advice) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.grass, color: AppTheme.primaryGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        advice.cropName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Stage: ${advice.currentStage}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.waterBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Day ${advice.daysAfterSowing}',
                    style: const TextStyle(
                      color: AppTheme.waterBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Text(advice.advice, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              advice.adviceLocal,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIrrigationCard(IrrigationAdvice? advice) {
    if (advice == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No irrigation data available'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.waterBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.water_drop,
                    color: AppTheme.waterBlue,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Next Irrigation',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        advice.nextIrrigationTime,
                        style: const TextStyle(
                          color: AppTheme.waterBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${advice.waterRequired} mm',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppTheme.waterBlue,
                      ),
                    ),
                    const Text(
                      'recommended',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Soil Moisture Indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Soil Moisture'),
                    Text(
                      '${advice.soilMoisturePercent}%',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: advice.soilMoisturePercent / 100,
                    backgroundColor: Colors.grey.shade200,
                    color: _getMoistureColor(advice.soilMoisturePercent),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dry',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      'Optimal',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      'Wet',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (advice.recommendation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceGrey,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: AppTheme.harvestGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        advice.recommendation!,
                        style: Theme.of(context).textTheme.bodySmall,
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

  Widget _buildPestAlertCard(PestAlert alert) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: alert.severity == 'high'
          ? AppTheme.errorRed.withOpacity(0.05)
          : AppTheme.warningOrange.withOpacity(0.05),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: alert.severity == 'high'
                ? AppTheme.errorRed.withOpacity(0.1)
                : AppTheme.warningOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.bug_report,
            color: alert.severity == 'high'
                ? AppTheme.errorRed
                : AppTheme.warningOrange,
          ),
        ),
        title: Text(alert.pestName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(alert.affectedCrop),
            Text(
              alert.prevention,
              style: TextStyle(color: AppTheme.primaryGreen, fontSize: 11),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.arrow_forward_ios, size: 16),
          onPressed: () {
            // Show pest details
          },
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildMarketTipsCard(List<MarketTip> tips) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: tips.map((tip) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    tip.trend == 'up' ? Icons.trending_up : Icons.trending_down,
                    color: tip.trend == 'up'
                        ? AppTheme.successGreen
                        : AppTheme.errorRed,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tip.cropName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          tip.message,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    tip.priceChange,
                    style: TextStyle(
                      color: tip.trend == 'up'
                          ? AppTheme.successGreen
                          : AppTheme.errorRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getTaskColor(String priority) {
    switch (priority) {
      case 'high':
        return AppTheme.errorRed;
      case 'medium':
        return AppTheme.warningOrange;
      default:
        return AppTheme.primaryGreen;
    }
  }

  IconData _getTaskIcon(String type) {
    switch (type) {
      case 'irrigation':
        return Icons.water_drop;
      case 'fertilizer':
        return Icons.science;
      case 'spray':
        return Icons.sanitizer;
      case 'harvest':
        return Icons.agriculture;
      default:
        return Icons.task_alt;
    }
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return Icons.wb_sunny;
      case 'cloudy':
        return Icons.cloud;
      case 'rainy':
        return Icons.grain;
      case 'partly_cloudy':
        return Icons.cloud_queue;
      default:
        return Icons.wb_sunny;
    }
  }

  Color _getMoistureColor(double percent) {
    if (percent < 30) return AppTheme.errorRed;
    if (percent < 50) return AppTheme.warningOrange;
    if (percent < 75) return AppTheme.successGreen;
    return AppTheme.waterBlue;
  }
}
