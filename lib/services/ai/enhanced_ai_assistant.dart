/// KisanForge AI - Enhanced AI Farming Assistant
/// Context-aware AI with real-time farm data integration

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../data/realtime_farm_data_service.dart';
import '../market/market_intelligence_service.dart';
import '../weather/weather_service.dart';

/// Enhanced AI Assistant with real-time context
class EnhancedAIAssistant {
  static final EnhancedAIAssistant _instance = EnhancedAIAssistant._internal();
  factory EnhancedAIAssistant() => _instance;
  EnhancedAIAssistant._internal();

  GenerativeModel? _model;
  ChatSession? _chatSession;
  final RealtimeFarmDataService _dataService = RealtimeFarmDataService();

  String? _lastFarmContext;
  DateTime? _contextTimestamp;
  static const _contextRefreshInterval = Duration(minutes: 5);

  /// System prompt for farming expertise
  static const String _systemPrompt = '''
You are KisanForge AI, an expert agricultural assistant for Indian farmers. 
You have deep knowledge of:
- Indian farming practices across all regions and seasons
- Kharif, Rabi, and Zaid cropping patterns
- Crop diseases, pests, and treatments specific to Indian conditions
- Government schemes (PM-KISAN, PMFBY, Kisan Credit Card, etc.)
- APMC mandi prices and market trends
- Weather patterns and their impact on Indian agriculture
- Soil types and irrigation methods
- Organic and sustainable farming practices
- Local languages and farming terminologies

IMPORTANT INSTRUCTIONS:
1. ALWAYS use the real-time farm data provided to give personalized advice
2. Consider the user's specific crops, location, weather, and soil type
3. Provide actionable, practical advice suitable for small to medium farmers
4. Include cost estimates in Indian Rupees when relevant
5. Mention government schemes when applicable
6. Suggest local alternatives when expensive solutions are mentioned
7. Be aware of seasonal timing for all recommendations
8. Warn about weather impacts based on current conditions
9. Consider market prices when advising on selling
10. Respond in the user's language when they write in Hindi/Marathi/other languages

RESPONSE FORMAT:
- Keep responses concise but comprehensive
- Use bullet points for lists
- Include specific quantities and timings
- Provide both immediate and long-term solutions
- Add relevant emojis for better readability
''';

  /// Initialize the enhanced AI assistant
  Future<void> initialize(String apiKey) async {
    try {
      _model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topP: 0.9,
          maxOutputTokens: 2048,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
        ],
      );

      // Start real-time data updates
      _dataService.startRealTimeUpdates();

      await _refreshContext();
      _startChatSession();
    } catch (e) {
      debugPrint('Enhanced AI initialization error: $e');
    }
  }

  void _startChatSession() {
    if (_model == null) return;

    _chatSession = _model!.startChat(history: [
      Content.text(_systemPrompt),
      if (_lastFarmContext != null) Content.text(_lastFarmContext!),
    ]);
  }

  Future<void> _refreshContext() async {
    try {
      _lastFarmContext = await _dataService.getAIContext();
      _contextTimestamp = DateTime.now();
    } catch (e) {
      debugPrint('Context refresh error: $e');
    }
  }

  Future<void> _ensureFreshContext() async {
    if (_contextTimestamp == null ||
        DateTime.now().difference(_contextTimestamp!) >
            _contextRefreshInterval) {
      await _refreshContext();
    }
  }

  /// Get AI response with real-time context
  Future<EnhancedChatResponse> getResponse({
    required String query,
    String? additionalContext,
    bool forceContextRefresh = false,
  }) async {
    try {
      // Refresh context if needed
      if (forceContextRefresh) {
        await _refreshContext();
        _startChatSession(); // Restart session with fresh context
      } else {
        await _ensureFreshContext();
      }

      if (_chatSession == null) {
        return _getFallbackResponse(query);
      }

      // Build the enhanced query
      final enhancedQuery = _buildEnhancedQuery(query, additionalContext);

      // Send to AI
      final response =
          await _chatSession!.sendMessage(Content.text(enhancedQuery));
      final responseText = response.text ?? 'Unable to process your query.';

      // Extract suggestions and actions
      final suggestions = _extractSmartSuggestions(query, responseText);
      final actions = _extractQuickActions(responseText);

      return EnhancedChatResponse(
        message: responseText,
        suggestions: suggestions,
        quickActions: actions,
        dataUsed: _getDataUsedSummary(),
        timestamp: DateTime.now(),
      );
    } catch (e) {
      debugPrint('AI response error: $e');
      return _getFallbackResponse(query);
    }
  }

  String _buildEnhancedQuery(String query, String? additionalContext) {
    final buffer = StringBuffer();

    buffer.writeln('User Query: $query');
    buffer.writeln('');

    if (additionalContext != null) {
      buffer.writeln('Additional Context: $additionalContext');
      buffer.writeln('');
    }

    if (_lastFarmContext != null) {
      buffer.writeln(
          '--- Current Farm Data (use this for personalized advice) ---');
      buffer.writeln(_lastFarmContext);
    }

    buffer.writeln('');
    buffer.writeln(
        'Please provide specific, actionable advice based on the above real-time data.');

    return buffer.toString();
  }

  List<String> _extractSmartSuggestions(String query, String response) {
    final suggestions = <String>[];
    final queryLower = query.toLowerCase();

    // Context-aware follow-up suggestions
    if (queryLower.contains('disease') || queryLower.contains('pest')) {
      suggestions.addAll([
        'Show me prevention tips',
        'What organic treatments are available?',
        'How to avoid this in future?',
      ]);
    } else if (queryLower.contains('weather') || queryLower.contains('rain')) {
      suggestions.addAll([
        'What should I do today?',
        'Irrigation schedule for this week',
        'Weather impact on my crops',
      ]);
    } else if (queryLower.contains('price') ||
        queryLower.contains('sell') ||
        queryLower.contains('market')) {
      suggestions.addAll([
        'Best time to sell this month',
        'Alternative markets nearby',
        'Storage tips for better prices',
      ]);
    } else if (queryLower.contains('fertilizer') ||
        queryLower.contains('soil')) {
      suggestions.addAll([
        'Organic alternatives',
        'Soil testing recommendation',
        'Cost-effective options',
      ]);
    } else {
      suggestions.addAll([
        'Tell me about weather impact',
        'Current market prices',
        'Any alerts for my farm?',
      ]);
    }

    return suggestions.take(4).toList();
  }

  List<QuickAction> _extractQuickActions(String response) {
    final actions = <QuickAction>[];

    // Parse response for actionable items
    if (response.contains('irrigat')) {
      actions.add(QuickAction(
        title: 'Schedule Irrigation',
        icon: '💧',
        actionType: ActionType.schedule,
      ));
    }
    if (response.contains('spray') ||
        response.contains('pesticide') ||
        response.contains('fungicide')) {
      actions.add(QuickAction(
        title: 'Set Spray Reminder',
        icon: '🧪',
        actionType: ActionType.reminder,
      ));
    }
    if (response.contains('sell') ||
        response.contains('market') ||
        response.contains('mandi')) {
      actions.add(QuickAction(
        title: 'Check Market Prices',
        icon: '💰',
        actionType: ActionType.navigate,
      ));
    }
    if (response.contains('weather') ||
        response.contains('rain') ||
        response.contains('forecast')) {
      actions.add(QuickAction(
        title: 'View Weather Forecast',
        icon: '🌤️',
        actionType: ActionType.navigate,
      ));
    }

    return actions;
  }

  String _getDataUsedSummary() {
    if (_contextTimestamp == null) return 'No farm data available';

    final age = DateTime.now().difference(_contextTimestamp!);
    if (age.inMinutes < 1) return 'Using real-time data';
    if (age.inMinutes < 5) return 'Data from ${age.inMinutes} min ago';
    return 'Data from ${age.inMinutes} minutes ago';
  }

  EnhancedChatResponse _getFallbackResponse(String query) {
    return EnhancedChatResponse(
      message: _getOfflineAdvice(query),
      suggestions: [
        'Try again when online',
        'Check offline guide',
        'Call Kisan helpline: 1800-180-1551',
      ],
      quickActions: [],
      dataUsed: 'Offline mode',
      timestamp: DateTime.now(),
    );
  }

  String _getOfflineAdvice(String query) {
    final queryLower = query.toLowerCase();

    if (queryLower.contains('disease') ||
        queryLower.contains('yellow') ||
        queryLower.contains('spot')) {
      return '''📱 **Offline Mode - Disease Guide**

Common symptoms and quick treatments:

🟡 **Yellow Leaves**
- Nitrogen deficiency: Apply urea 2-3 kg per acre
- Overwatering: Reduce irrigation frequency
- Virus: Remove affected plants

🟤 **Brown Spots**
- Fungal infection: Apply Mancozeb 2.5g/L water
- Bacterial blight: Use Copper oxychloride

🪲 **Pest Damage**
- Aphids/Thrips: Neem oil spray (5ml/L)
- Caterpillars: Manual removal or Bt spray

_For accurate diagnosis, please take a clear photo when online._

📞 **Kisan Call Center**: 1800-180-1551 (Free)''';
    }

    if (queryLower.contains('water') || queryLower.contains('irrigation')) {
      return '''💧 **Offline Irrigation Guide**

**General Rules:**
• Morning irrigation (6-9 AM) is best
• Avoid afternoon watering in summer
• Check soil moisture before irrigating

**Crop-wise Frequency:**
• Rice: Keep flooded 5cm during tillering
• Wheat: Every 20-25 days
• Vegetables: Every 3-5 days
• Cotton: Every 15-20 days

**Signs of Over/Under Watering:**
• Wilting in afternoon = needs water
• Yellow lower leaves = too much water

_Connect to internet for personalized advice based on your weather._''';
    }

    return '''📱 **Offline Mode**

I'm currently unable to access real-time data. Here's what you can do:

1. 🌾 Check our offline disease guide
2. 📖 Browse saved farming tips
3. 📞 Call Kisan Helpline: 1800-180-1551

I'll provide personalized advice based on your farm data once you're back online.

_Your question has been saved and will be answered when connected._''';
  }

  /// Get proactive alerts and suggestions
  Future<List<ProactiveAlert>> getProactiveAlerts() async {
    await _ensureFreshContext();
    final snapshot = await _dataService.getFarmDataSnapshot();

    final alerts = <ProactiveAlert>[];

    // Weather-based alerts
    if (snapshot.currentWeather != null) {
      final temp = snapshot.currentWeather!.temperature;
      final humidity = snapshot.currentWeather!.humidity;

      if (temp > 38) {
        alerts.add(ProactiveAlert(
          type: AlertType.urgent,
          title: 'Heat Stress Warning',
          message:
              'Temperature is ${temp.toStringAsFixed(0)}°C. Consider providing shade and extra irrigation.',
          action: 'Get heat protection tips',
        ));
      }

      if (humidity > 85) {
        alerts.add(ProactiveAlert(
          type: AlertType.warning,
          title: 'High Humidity Alert',
          message:
              'Humidity is ${humidity.toStringAsFixed(0)}%. Watch for fungal diseases.',
          action: 'Prevention measures',
        ));
      }
    }

    // Market-based alerts
    for (final entry in snapshot.cropPrices.entries) {
      if (entry.value.trend.trend == PriceTrend.stronglyBullish) {
        alerts.add(ProactiveAlert(
          type: AlertType.opportunity,
          title: '${entry.key} Price Rising',
          message:
              'Prices up ${entry.value.trend.percentChange.toStringAsFixed(1)}%. Good time to sell!',
          action: 'Check market details',
        ));
      }
    }

    // Add weather alerts
    for (final alert in snapshot.agriAlerts.take(2)) {
      alerts.add(ProactiveAlert(
        type: alert.severity == Severity.critical
            ? AlertType.urgent
            : AlertType.warning,
        title: alert.title,
        message: alert.message,
        action: alert.actions.isNotEmpty ? alert.actions.first : null,
      ));
    }

    return alerts;
  }

  /// Dispose resources
  void dispose() {
    _dataService.stopRealTimeUpdates();
  }
}

/// Enhanced chat response with additional context
class EnhancedChatResponse {
  final String message;
  final List<String> suggestions;
  final List<QuickAction> quickActions;
  final String dataUsed;
  final DateTime timestamp;

  EnhancedChatResponse({
    required this.message,
    this.suggestions = const [],
    this.quickActions = const [],
    required this.dataUsed,
    required this.timestamp,
  });
}

/// Quick action button
class QuickAction {
  final String title;
  final String icon;
  final ActionType actionType;
  final String? destination;

  QuickAction({
    required this.title,
    required this.icon,
    required this.actionType,
    this.destination,
  });
}

enum ActionType { navigate, reminder, schedule, call, share }

/// Proactive alert
class ProactiveAlert {
  final AlertType type;
  final String title;
  final String message;
  final String? action;

  ProactiveAlert({
    required this.type,
    required this.title,
    required this.message,
    this.action,
  });
}

enum AlertType { urgent, warning, opportunity, info }
