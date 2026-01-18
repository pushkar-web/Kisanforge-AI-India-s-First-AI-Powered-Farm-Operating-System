/// KisanForge AI - AI Farming Assistant
/// Gemini-powered chatbot for farming queries

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIFarmingAssistant {
  static final AIFarmingAssistant _instance = AIFarmingAssistant._internal();
  factory AIFarmingAssistant() => _instance;
  AIFarmingAssistant._internal();

  GenerativeModel? _model;
  ChatSession? _chatSession;
  final List<ChatMessage> _conversationHistory = [];

  /// Initialize the AI assistant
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
      );
      _chatSession = _model!.startChat(history: [
        Content.text(_systemPrompt),
      ]);
    } catch (e) {
      debugPrint('AI Assistant initialization error: $e');
    }
  }

  /// Get farming advice
  Future<ChatResponse> getAdvice({
    required String query,
    String? cropName,
    String? location,
    Map<String, dynamic>? farmContext,
  }) async {
    try {
      final contextInfo = _buildContext(cropName, location, farmContext);
      final fullQuery = '$contextInfo\n\nFarmer Query: $query';

      _conversationHistory.add(ChatMessage(
        role: MessageRole.user,
        content: query,
        timestamp: DateTime.now(),
      ));

      if (_chatSession == null) {
        return _getFallbackResponse(query);
      }

      final response = await _chatSession!.sendMessage(Content.text(fullQuery));
      final responseText = response.text ?? 'Unable to process your query.';

      _conversationHistory.add(ChatMessage(
        role: MessageRole.assistant,
        content: responseText,
        timestamp: DateTime.now(),
      ));

      return ChatResponse(
        message: responseText,
        suggestions: _extractSuggestions(responseText),
        relatedTopics: _getRelatedTopics(query),
      );
    } catch (e) {
      debugPrint('AI query error: $e');
      return _getFallbackResponse(query);
    }
  }

  /// Diagnose crop disease from description
  Future<DiseaseAnalysis> diagnoseCropIssue({
    required String symptoms,
    required String cropName,
    String? growthStage,
    Map<String, dynamic>? environmentData,
  }) async {
    try {
      final query = '''
Analyze the following crop issue:
Crop: $cropName
Growth Stage: ${growthStage ?? 'Unknown'}
Symptoms: $symptoms
Environment: ${environmentData?.toString() ?? 'Not provided'}

Provide:
1. Possible diseases/issues (ranked by likelihood)
2. Recommended treatment
3. Prevention measures
4. Urgency level (1-5)
''';

      if (_chatSession == null) {
        return DiseaseAnalysis(
          possibleDiseases: ['Unable to analyze - AI not initialized'],
          recommendedTreatment: 'Consult local agricultural expert',
          preventionMeasures: [],
          urgencyLevel: 3,
          confidence: 0,
        );
      }

      final response = await _chatSession!.sendMessage(Content.text(query));
      return _parseDiseaseAnalysis(response.text ?? '');
    } catch (e) {
      return DiseaseAnalysis(
        possibleDiseases: ['Analysis failed'],
        recommendedTreatment: 'Please try again or consult expert',
        preventionMeasures: [],
        urgencyLevel: 3,
        confidence: 0,
      );
    }
  }

  /// Get market timing advice
  Future<MarketAdvice> getMarketAdvice({
    required String cropName,
    required double quantity,
    required String location,
    double? currentPrice,
  }) async {
    try {
      final query = '''
Provide market selling advice for:
Crop: $cropName
Quantity: $quantity quintals
Location: $location
Current Market Price: ${currentPrice != null ? '₹$currentPrice/quintal' : 'Unknown'}

Advise on:
1. Best time to sell
2. Price trend prediction
3. Storage recommendations
4. Alternative markets
''';

      if (_chatSession == null) {
        return MarketAdvice(
          recommendation: 'Monitor local mandi prices',
          bestSellingTime: 'Morning hours typically have better prices',
          priceOutlook: 'Stable',
          alternatives: ['Local mandi', 'Direct sale to processors'],
        );
      }

      final response = await _chatSession!.sendMessage(Content.text(query));
      return _parseMarketAdvice(response.text ?? '');
    } catch (e) {
      return MarketAdvice(
        recommendation: 'Unable to get market advice',
        bestSellingTime: 'Consult local traders',
        priceOutlook: 'Unknown',
        alternatives: [],
      );
    }
  }

  /// Get weather-based farming recommendations
  Future<WeatherFarmingAdvice> getWeatherAdvice({
    required String cropName,
    required double temperature,
    required double humidity,
    double? rainfall,
    String? forecast,
  }) async {
    final query = '''
Weather-based farming advice:
Crop: $cropName
Temperature: $temperature°C
Humidity: $humidity%
Recent Rainfall: ${rainfall ?? 0}mm
Forecast: ${forecast ?? 'Not available'}

Recommend:
1. Irrigation schedule
2. Protection measures needed
3. Optimal activities for today
4. Any weather warnings
''';

    try {
      if (_chatSession == null) {
        return _getDefaultWeatherAdvice(temperature, humidity, rainfall);
      }

      final response = await _chatSession!.sendMessage(Content.text(query));
      return _parseWeatherAdvice(response.text ?? '');
    } catch (e) {
      return _getDefaultWeatherAdvice(temperature, humidity, rainfall);
    }
  }

  /// Get conversation history
  List<ChatMessage> get conversationHistory => List.unmodifiable(_conversationHistory);

  /// Clear conversation
  void clearConversation() {
    _conversationHistory.clear();
    _chatSession = _model?.startChat();
  }

  // Private methods
  String _buildContext(String? cropName, String? location, Map<String, dynamic>? farmContext) {
    final buffer = StringBuffer('Context:\n');
    if (cropName != null) buffer.writeln('Crop: $cropName');
    if (location != null) buffer.writeln('Location: $location');
    if (farmContext != null) {
      farmContext.forEach((key, value) {
        buffer.writeln('$key: $value');
      });
    }
    return buffer.toString();
  }

  List<String> _extractSuggestions(String response) {
    // Extract actionable items from response
    final suggestions = <String>[];
    final lines = response.split('\n');
    for (final line in lines) {
      if (line.contains('•') || line.contains('-') || line.startsWith(RegExp(r'\d+\.'))) {
        final cleaned = line.replaceAll(RegExp(r'^[\s\-•\d.]+'), '').trim();
        if (cleaned.isNotEmpty && cleaned.length < 100) {
          suggestions.add(cleaned);
        }
      }
    }
    return suggestions.take(5).toList();
  }

  List<String> _getRelatedTopics(String query) {
    final topics = <String>[];
    final queryLower = query.toLowerCase();

    if (queryLower.contains('disease') || queryLower.contains('pest')) {
      topics.addAll(['Organic pesticides', 'Disease prevention', 'Integrated pest management']);
    }
    if (queryLower.contains('water') || queryLower.contains('irrigation')) {
      topics.addAll(['Drip irrigation', 'Water conservation', 'Soil moisture']);
    }
    if (queryLower.contains('fertilizer') || queryLower.contains('nutrition')) {
      topics.addAll(['Organic farming', 'Soil testing', 'Composting']);
    }
    if (queryLower.contains('price') || queryLower.contains('market')) {
      topics.addAll(['MSP rates', 'Direct marketing', 'Mandi prices']);
    }

    return topics.take(3).toList();
  }

  ChatResponse _getFallbackResponse(String query) {
    final responses = _fallbackResponses;
    final queryLower = query.toLowerCase();

    for (final entry in responses.entries) {
      if (queryLower.contains(entry.key)) {
        return ChatResponse(
          message: entry.value,
          suggestions: [],
          relatedTopics: _getRelatedTopics(query),
        );
      }
    }

    return ChatResponse(
      message: 'I apologize, but I\'m currently unable to process your query. Please check your internet connection or try again later. For urgent matters, please consult your local agricultural officer.',
      suggestions: ['Check internet connection', 'Try simpler query', 'Contact local expert'],
      relatedTopics: [],
    );
  }

  DiseaseAnalysis _parseDiseaseAnalysis(String response) {
    // Simple parsing - in production, use structured output
    return DiseaseAnalysis(
      possibleDiseases: _extractListItems(response, 'disease'),
      recommendedTreatment: _extractSection(response, 'treatment'),
      preventionMeasures: _extractListItems(response, 'prevention'),
      urgencyLevel: _extractUrgency(response),
      confidence: 0.75,
    );
  }

  MarketAdvice _parseMarketAdvice(String response) {
    return MarketAdvice(
      recommendation: _extractSection(response, 'recommendation'),
      bestSellingTime: _extractSection(response, 'time'),
      priceOutlook: _extractSection(response, 'trend'),
      alternatives: _extractListItems(response, 'alternative'),
    );
  }

  WeatherFarmingAdvice _parseWeatherAdvice(String response) {
    return WeatherFarmingAdvice(
      irrigationAdvice: _extractSection(response, 'irrigation'),
      protectionMeasures: _extractListItems(response, 'protection'),
      recommendedActivities: _extractListItems(response, 'activities'),
      warnings: _extractListItems(response, 'warning'),
    );
  }

  WeatherFarmingAdvice _getDefaultWeatherAdvice(double temp, double humidity, double? rainfall) {
    final activities = <String>[];
    final warnings = <String>[];

    if (temp > 35) {
      warnings.add('High temperature - avoid midday fieldwork');
      activities.add('Irrigate in early morning or evening');
    }
    if (temp < 10) {
      warnings.add('Low temperature - protect sensitive crops');
    }
    if (humidity > 80) {
      warnings.add('High humidity - watch for fungal diseases');
    }
    if ((rainfall ?? 0) > 50) {
      activities.add('Check drainage systems');
      activities.add('Delay fertilizer application');
    }

    return WeatherFarmingAdvice(
      irrigationAdvice: temp > 30 ? 'Increase irrigation frequency' : 'Normal irrigation',
      protectionMeasures: warnings.isEmpty ? ['No special measures needed'] : warnings,
      recommendedActivities: activities.isEmpty ? ['Normal farming activities'] : activities,
      warnings: warnings,
    );
  }

  List<String> _extractListItems(String text, String keyword) {
    // Simple extraction - find lines near keyword
    final items = <String>[];
    final lines = text.split('\n');
    bool inSection = false;

    for (final line in lines) {
      if (line.toLowerCase().contains(keyword)) {
        inSection = true;
        continue;
      }
      if (inSection && (line.contains('•') || line.contains('-') || line.startsWith(RegExp(r'\d+\.')))) {
        final cleaned = line.replaceAll(RegExp(r'^[\s\-•\d.]+'), '').trim();
        if (cleaned.isNotEmpty) items.add(cleaned);
      }
      if (inSection && line.isEmpty) inSection = false;
    }
    return items.take(5).toList();
  }

  String _extractSection(String text, String keyword) {
    final lines = text.split('\n');
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].toLowerCase().contains(keyword)) {
        if (i + 1 < lines.length) {
          return lines[i + 1].replaceAll(RegExp(r'^[\s\-•\d.]+'), '').trim();
        }
      }
    }
    return 'Information not available';
  }

  int _extractUrgency(String text) {
    final textLower = text.toLowerCase();
    if (textLower.contains('critical') || textLower.contains('immediate')) return 5;
    if (textLower.contains('high') || textLower.contains('urgent')) return 4;
    if (textLower.contains('moderate') || textLower.contains('medium')) return 3;
    if (textLower.contains('low') || textLower.contains('minor')) return 2;
    return 3;
  }

  static const String _systemPrompt = '''
You are KisanForge AI, an expert agricultural assistant for Indian farmers. You provide advice in a simple, practical manner that farmers can easily understand and implement.

Key guidelines:
1. Use simple language, avoid complex jargon
2. Provide actionable, practical advice
3. Consider local Indian farming conditions
4. Be aware of seasonal patterns in India (Kharif, Rabi, Zaid seasons)
5. Know about common Indian crops: Rice, Wheat, Cotton, Sugarcane, Pulses, Vegetables
6. Understand Indian soil types and climate zones
7. Be familiar with government schemes (PM-KISAN, crop insurance, MSP)
8. Provide costs in Indian Rupees when relevant
9. Consider small and marginal farmer constraints
10. Suggest both traditional and modern solutions

Always be encouraging and supportive. If unsure, recommend consulting local agricultural extension officers.
''';

  Map<String, String> get _fallbackResponses => {
    'irrigation': 'For optimal irrigation, water early morning or late evening to reduce evaporation. Check soil moisture 4 inches deep - if dry, irrigate.',
    'fertilizer': 'Apply fertilizer based on soil test results. For most crops, apply NPK in split doses - 50% at sowing, 25% at tillering, 25% at flowering.',
    'pest': 'For pest control, first identify the pest correctly. Use neem-based solutions for minor infestations. For severe cases, consult your local KVK.',
    'disease': 'Monitor crops regularly for disease symptoms. Remove infected plants immediately. Ensure good drainage and avoid over-irrigation.',
    'weather': 'Check daily weather forecasts. Protect young plants from extreme heat/cold. Ensure drainage is ready for heavy rains.',
    'price': 'Check eNAM portal for current mandi prices. Compare prices across nearby markets. Consider direct sale to FPOs for better rates.',
    'loan': 'KCC (Kisan Credit Card) offers loans at 4% interest. Visit your nearest bank with land documents. Check eligibility for PM-KISAN.',
    'seed': 'Buy certified seeds from authorized dealers. Check for germination percentage (should be >85%). Store seeds in cool, dry place.',
  };
}

// Data Classes
class ChatMessage {
  final MessageRole role;
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

enum MessageRole { user, assistant }

class ChatResponse {
  final String message;
  final List<String> suggestions;
  final List<String> relatedTopics;

  ChatResponse({
    required this.message,
    required this.suggestions,
    required this.relatedTopics,
  });
}

class DiseaseAnalysis {
  final List<String> possibleDiseases;
  final String recommendedTreatment;
  final List<String> preventionMeasures;
  final int urgencyLevel;
  final double confidence;

  DiseaseAnalysis({
    required this.possibleDiseases,
    required this.recommendedTreatment,
    required this.preventionMeasures,
    required this.urgencyLevel,
    required this.confidence,
  });
}

class MarketAdvice {
  final String recommendation;
  final String bestSellingTime;
  final String priceOutlook;
  final List<String> alternatives;

  MarketAdvice({
    required this.recommendation,
    required this.bestSellingTime,
    required this.priceOutlook,
    required this.alternatives,
  });
}

class WeatherFarmingAdvice {
  final String irrigationAdvice;
  final List<String> protectionMeasures;
  final List<String> recommendedActivities;
  final List<String> warnings;

  WeatherFarmingAdvice({
    required this.irrigationAdvice,
    required this.protectionMeasures,
    required this.recommendedActivities,
    required this.warnings,
  });
}
