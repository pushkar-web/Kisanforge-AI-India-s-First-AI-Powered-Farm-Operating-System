/// KisanForge AI - Voice Command Processor
/// Natural language voice commands for hands-free farm management

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/realtime_farm_data_service.dart';
import '../weather/weather_service.dart';
import '../soil/soil_monitoring_service.dart';
import '../market/market_intelligence_service.dart';

/// Voice Command Processor for hands-free farming assistance
class VoiceCommandProcessor {
  static final VoiceCommandProcessor _instance =
      VoiceCommandProcessor._internal();
  factory VoiceCommandProcessor() => _instance;
  VoiceCommandProcessor._internal();

  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  final RealtimeFarmDataService _farmDataService = RealtimeFarmDataService();
  final WeatherService _weatherService = WeatherService();
  final SoilMonitoringService _soilService = SoilMonitoringService();

  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLocale = 'en_IN';

  final _commandStreamController =
      StreamController<VoiceCommandEvent>.broadcast();
  Stream<VoiceCommandEvent> get commandStream =>
      _commandStreamController.stream;

  /// Initialize voice services
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Initialize speech to text
      final available = await _speechToText.initialize(
        onError: (error) => debugPrint('Speech error: $error'),
        onStatus: (status) => debugPrint('Speech status: $status'),
      );

      if (!available) {
        debugPrint('Speech recognition not available');
        return false;
      }

      // Initialize TTS
      await _flutterTts.setLanguage('en-IN');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _isInitialized = true;
      return true;
    } catch (e) {
      debugPrint('Voice processor init error: $e');
      return false;
    }
  }

  /// Set language for voice recognition
  Future<void> setLanguage(String locale) async {
    _currentLocale = locale;
    await _flutterTts.setLanguage(locale);
  }

  /// Start listening for voice commands
  Future<void> startListening({
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (_isListening) return;

    _isListening = true;
    _commandStreamController.add(VoiceCommandEvent(
      type: VoiceEventType.started,
      message: 'Listening...',
    ));

    await _speechToText.listen(
      onResult: (result) async {
        if (result.finalResult) {
          _commandStreamController.add(VoiceCommandEvent(
            type: VoiceEventType.recognized,
            message: result.recognizedWords,
            confidence: result.confidence,
          ));

          // Process the command
          final commandResult = await processCommand(result.recognizedWords);
          _commandStreamController.add(VoiceCommandEvent(
            type: VoiceEventType.processed,
            message: commandResult.spokenResponse,
            result: commandResult,
          ));
        }
      },
      listenFor: listenFor ?? const Duration(seconds: 30),
      pauseFor: pauseFor ?? const Duration(seconds: 3),
      localeId: _currentLocale,
      listenMode: ListenMode.confirmation,
    );
  }

  /// Stop listening
  Future<void> stopListening() async {
    if (!_isListening) return;

    await _speechToText.stop();
    _isListening = false;
    _commandStreamController.add(VoiceCommandEvent(
      type: VoiceEventType.stopped,
      message: 'Stopped listening',
    ));
  }

  /// Process a voice command
  Future<VoiceCommandResult> processCommand(String command) async {
    final normalizedCommand = command.toLowerCase().trim();

    // Detect command type
    final commandType = _detectCommandType(normalizedCommand);

    VoiceCommandResult result;

    switch (commandType) {
      case VoiceCommandType.weather:
        result = await _handleWeatherCommand(normalizedCommand);
        break;
      case VoiceCommandType.irrigation:
        result = await _handleIrrigationCommand(normalizedCommand);
        break;
      case VoiceCommandType.marketPrice:
        result = await _handleMarketCommand(normalizedCommand);
        break;
      case VoiceCommandType.cropStatus:
        result = await _handleCropStatusCommand(normalizedCommand);
        break;
      case VoiceCommandType.soilStatus:
        result = await _handleSoilCommand(normalizedCommand);
        break;
      case VoiceCommandType.task:
        result = await _handleTaskCommand(normalizedCommand);
        break;
      case VoiceCommandType.alert:
        result = await _handleAlertCommand(normalizedCommand);
        break;
      case VoiceCommandType.help:
        result = _getHelpResponse();
        break;
      default:
        result = VoiceCommandResult(
          success: false,
          commandType: VoiceCommandType.unknown,
          spokenResponse:
              "I didn't understand that command. Say 'help' for available commands.",
          spokenResponseLocal:
              "मला ते समजले नाही. उपलब्ध आदेशांसाठी 'मदत' म्हणा.",
        );
    }

    // Speak the response
    await speak(result.spokenResponse);

    return result;
  }

  /// Speak text using TTS
  Future<void> speak(String text, {String? language}) async {
    if (language != null) {
      await _flutterTts.setLanguage(language);
    }
    await _flutterTts.speak(text);
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }

  // Command Detection
  VoiceCommandType _detectCommandType(String command) {
    // Weather commands
    if (_matchesAny(command, [
      'weather',
      'temperature',
      'rain',
      'forecast',
      'hot',
      'cold',
      'मौसम',
      'तापमान',
      'पाऊस',
      'गरम',
      'थंड',
      'बारिश',
      'गर्मी',
    ])) {
      return VoiceCommandType.weather;
    }

    // Irrigation commands
    if (_matchesAny(command, [
      'water',
      'irrigate',
      'irrigation',
      'moisture',
      'watering',
      'पाणी',
      'सिंचन',
      'पानी',
      'सिंचाई',
      'ओलावा',
    ])) {
      return VoiceCommandType.irrigation;
    }

    // Market/price commands
    if (_matchesAny(command, [
      'price',
      'market',
      'sell',
      'mandi',
      'rate',
      'cost',
      'भाव',
      'बाजार',
      'किंमत',
      'मंडी',
      'विक्री',
    ])) {
      return VoiceCommandType.marketPrice;
    }

    // Crop status commands
    if (_matchesAny(command, [
      'crop',
      'plant',
      'growth',
      'harvest',
      'disease',
      'health',
      'पीक',
      'रोप',
      'वाढ',
      'कापणी',
      'रोग',
      'फसल',
    ])) {
      return VoiceCommandType.cropStatus;
    }

    // Soil commands
    if (_matchesAny(command, [
      'soil',
      'fertilizer',
      'nutrient',
      'ph',
      'npk',
      'जमीन',
      'माती',
      'खत',
      'मिट्टी',
    ])) {
      return VoiceCommandType.soilStatus;
    }

    // Task commands
    if (_matchesAny(command, [
      'task',
      'todo',
      'schedule',
      'reminder',
      'activity',
      'काम',
      'कार्य',
      'याद',
    ])) {
      return VoiceCommandType.task;
    }

    // Alert commands
    if (_matchesAny(command, [
      'alert',
      'warning',
      'notification',
      'danger',
      'सूचना',
      'चेतावणी',
      'खतरा',
    ])) {
      return VoiceCommandType.alert;
    }

    // Help command
    if (_matchesAny(command, [
      'help',
      'how',
      'what can',
      'commands',
      'मदत',
      'सहायता',
      'मदद',
    ])) {
      return VoiceCommandType.help;
    }

    return VoiceCommandType.unknown;
  }

  bool _matchesAny(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }

  // Command Handlers
  Future<VoiceCommandResult> _handleWeatherCommand(String command) async {
    try {
      final snapshot = await _farmDataService.getFarmDataSnapshot();
      final weather = snapshot.currentWeather;

      if (weather == null) {
        return VoiceCommandResult(
          success: false,
          commandType: VoiceCommandType.weather,
          spokenResponse:
              "Unable to fetch weather data. Please check your connection.",
          spokenResponseLocal: "हवामान डेटा मिळू शकला नाही. कनेक्शन तपासा.",
        );
      }

      final temp = weather.temperature.toStringAsFixed(0);
      final humidity = weather.humidity.toStringAsFixed(0);
      final condition = weather.condition;
      final rainfall = weather.rainfall?.toStringAsFixed(0) ?? '0';

      String advice = '';
      if (weather.temperature > 38) {
        advice = 'High temperature alert. Consider irrigating in evening. ';
      } else if ((weather.rainfall ?? 0) > 10) {
        advice = 'Rain expected. Avoid spraying pesticides today. ';
      }

      return VoiceCommandResult(
        success: true,
        commandType: VoiceCommandType.weather,
        spokenResponse:
            "Current weather: Temperature is $temp degrees, humidity $humidity percent, condition is $condition. Expected rainfall: $rainfall millimeters. $advice",
        spokenResponseLocal:
            "सध्याचे हवामान: तापमान $temp अंश, आर्द्रता $humidity टक्के. पाऊस: $rainfall मिमी.",
        data: {
          'temperature': weather.temperature,
          'humidity': weather.humidity,
          'condition': condition,
          'rainfall': weather.rainfall,
        },
        followUpSuggestions: [
          'Should I irrigate today?',
          'What about tomorrow\'s weather?',
          'Any weather alerts?',
        ],
      );
    } catch (e) {
      return VoiceCommandResult(
        success: false,
        commandType: VoiceCommandType.weather,
        spokenResponse: "Error fetching weather. Please try again.",
      );
    }
  }

  Future<VoiceCommandResult> _handleIrrigationCommand(String command) async {
    try {
      final snapshot = await _farmDataService.getFarmDataSnapshot();
      final weather = snapshot.currentWeather;
      final primaryFarm = snapshot.primaryFarm;

      String response = '';
      bool shouldIrrigate = true;
      String reason = '';

      // Check weather conditions
      if (weather != null) {
        final rainfall = weather.rainfall ?? 0;
        final temp = weather.temperature;

        if (rainfall > 10) {
          shouldIrrigate = false;
          reason = 'Rain is expected today';
        } else if (temp > 38) {
          shouldIrrigate = true;
          reason = 'High temperature requires extra watering';
        }
      }

      // Check soil moisture if available
      if (primaryFarm != null) {
        final cropType = primaryFarm.currentCrops.isNotEmpty
            ? primaryFarm.currentCrops.first
            : 'general';

        final recommendation = _soilService.getIrrigationRecommendation(
          currentMoisture: 45, // Would come from sensor
          cropType: cropType,
          soilType: primaryFarm.soilType,
          temperature: weather?.temperature,
          expectedRainfall: weather?.rainfall,
        );

        shouldIrrigate = recommendation.shouldIrrigate;
        response = recommendation.reasoningEn;
      }

      if (shouldIrrigate) {
        response =
            "Yes, irrigation is recommended. $reason. Best time: early morning or evening.";
      } else {
        response =
            "No irrigation needed right now. $reason. Check again tomorrow.";
      }

      return VoiceCommandResult(
        success: true,
        commandType: VoiceCommandType.irrigation,
        spokenResponse: response,
        spokenResponseLocal: shouldIrrigate
            ? "होय, सिंचन आवश्यक आहे. सकाळी किंवा संध्याकाळी करा."
            : "सध्या सिंचन आवश्यक नाही.",
        data: {'shouldIrrigate': shouldIrrigate, 'reason': reason},
        action: shouldIrrigate ? VoiceAction.setReminder : null,
        followUpSuggestions: [
          'How much water needed?',
          'Set irrigation reminder',
          'Check soil moisture',
        ],
      );
    } catch (e) {
      return VoiceCommandResult(
        success: false,
        commandType: VoiceCommandType.irrigation,
        spokenResponse: "Error checking irrigation status. Please try again.",
      );
    }
  }

  Future<VoiceCommandResult> _handleMarketCommand(String command) async {
    try {
      final snapshot = await _farmDataService.getFarmDataSnapshot();

      if (snapshot.cropPrices.isEmpty) {
        return VoiceCommandResult(
          success: false,
          commandType: VoiceCommandType.marketPrice,
          spokenResponse:
              "No market data available. Please add crops to your farm profile.",
        );
      }

      final buffer = StringBuffer();
      buffer.write("Here are today's market prices: ");

      for (final entry in snapshot.cropPrices.entries) {
        final crop = entry.key;
        final data = entry.value;
        final trend = data.trend.trend == PriceTrend.stronglyBullish
            ? 'rising'
            : data.trend.trend == PriceTrend.stronglyBearish
                ? 'falling'
                : 'stable';

        buffer.write(
            "$crop is at ${data.currentPrice?.modalPrice.toStringAsFixed(0) ?? 'N/A'} rupees per quintal, prices are $trend. ");
      }

      // Add selling advice
      final bestSelling = snapshot.cropPrices.entries
          .where((e) => e.value.trend.trend == PriceTrend.stronglyBullish)
          .map((e) => e.key)
          .toList();

      if (bestSelling.isNotEmpty) {
        buffer.write("Good time to sell: ${bestSelling.join(', ')}.");
      }

      return VoiceCommandResult(
        success: true,
        commandType: VoiceCommandType.marketPrice,
        spokenResponse: buffer.toString(),
        spokenResponseLocal: "आजचे बाजार भाव उपलब्ध आहेत.",
        data: snapshot.cropPrices,
        followUpSuggestions: [
          'Best time to sell wheat?',
          'Price trend for next week',
          'Nearby mandis',
        ],
      );
    } catch (e) {
      return VoiceCommandResult(
        success: false,
        commandType: VoiceCommandType.marketPrice,
        spokenResponse: "Error fetching market prices. Please try again.",
      );
    }
  }

  Future<VoiceCommandResult> _handleCropStatusCommand(String command) async {
    try {
      final snapshot = await _farmDataService.getFarmDataSnapshot();
      final farm = snapshot.primaryFarm;

      if (farm == null || farm.currentCrops.isEmpty) {
        return VoiceCommandResult(
          success: false,
          commandType: VoiceCommandType.cropStatus,
          spokenResponse:
              "No crops registered. Please add crops to your farm profile.",
        );
      }

      final buffer = StringBuffer();
      buffer.write("Your farm status: ");
      buffer.write(
          "You have ${farm.currentCrops.length} crops growing: ${farm.currentCrops.join(', ')}. ");

      // Add health score
      buffer.write(
          "Overall farm health is ${(snapshot.farmHealthScore * 100).toStringAsFixed(0)} percent. ");

      // Add any alerts
      if (snapshot.insights.isNotEmpty) {
        final topInsight = snapshot.insights.first;
        buffer.write("Alert: ${topInsight.title}. ");
      }

      return VoiceCommandResult(
        success: true,
        commandType: VoiceCommandType.cropStatus,
        spokenResponse: buffer.toString(),
        data: {
          'crops': farm.currentCrops,
          'healthScore': snapshot.farmHealthScore,
        },
        followUpSuggestions: [
          'Scan for diseases',
          'Fertilizer schedule',
          'Expected harvest date',
        ],
      );
    } catch (e) {
      return VoiceCommandResult(
        success: false,
        commandType: VoiceCommandType.cropStatus,
        spokenResponse: "Error fetching crop status. Please try again.",
      );
    }
  }

  Future<VoiceCommandResult> _handleSoilCommand(String command) async {
    return VoiceCommandResult(
      success: true,
      commandType: VoiceCommandType.soilStatus,
      spokenResponse:
          "To check soil status, please connect a Bluetooth soil sensor or enter readings manually in the app.",
      spokenResponseLocal:
          "माती तपासणीसाठी ब्लूटूथ सेन्सर जोडा किंवा अॅपमध्ये मॅन्युअली रीडिंग एंटर करा.",
      followUpSuggestions: [
        'Connect soil sensor',
        'Enter manual reading',
        'View last reading',
      ],
    );
  }

  Future<VoiceCommandResult> _handleTaskCommand(String command) async {
    try {
      final snapshot = await _farmDataService.getFarmDataSnapshot();

      // Generate today's tasks based on conditions
      final tasks = <String>[];

      // Weather-based tasks
      if (snapshot.currentWeather != null) {
        final temp = snapshot.currentWeather!.temperature;
        final rain = snapshot.currentWeather!.rainfall ?? 0;

        if (temp > 35 && rain < 5) {
          tasks.add('Check irrigation - high temperature today');
        }
        if (rain < 5 && temp < 32) {
          tasks.add('Good day for pesticide spraying');
        }
      }

      // Market-based tasks
      for (final entry in snapshot.cropPrices.entries) {
        if (entry.value.trend.trend == PriceTrend.stronglyBullish) {
          tasks.add('Consider selling ${entry.key} - prices rising');
        }
      }

      // Default tasks
      if (tasks.isEmpty) {
        tasks.addAll([
          'Check crop health',
          'Monitor irrigation',
          'Review weather forecast',
        ]);
      }

      final response =
          "Here are your tasks for today: ${tasks.take(3).join('. ')}. ";

      return VoiceCommandResult(
        success: true,
        commandType: VoiceCommandType.task,
        spokenResponse: response,
        data: {'tasks': tasks},
        followUpSuggestions: [
          'Set reminder',
          'Add new task',
          'Complete task',
        ],
      );
    } catch (e) {
      return VoiceCommandResult(
        success: false,
        commandType: VoiceCommandType.task,
        spokenResponse: "Error fetching tasks. Please try again.",
      );
    }
  }

  Future<VoiceCommandResult> _handleAlertCommand(String command) async {
    try {
      final snapshot = await _farmDataService.getFarmDataSnapshot();

      if (snapshot.agriAlerts.isEmpty && snapshot.insights.isEmpty) {
        return VoiceCommandResult(
          success: true,
          commandType: VoiceCommandType.alert,
          spokenResponse: "No alerts at this time. Your farm is doing well!",
          spokenResponseLocal:
              "सध्या कोणतीही सूचना नाही. तुमचे शेत चांगले आहे!",
        );
      }

      final buffer = StringBuffer();
      buffer.write(
          "You have ${snapshot.agriAlerts.length + snapshot.insights.length} alerts: ");

      for (final alert in snapshot.agriAlerts.take(2)) {
        buffer.write("${alert.severity.name} priority: ${alert.title}. ");
      }

      for (final insight in snapshot.insights.take(2)) {
        buffer.write("${insight.title}. ");
      }

      return VoiceCommandResult(
        success: true,
        commandType: VoiceCommandType.alert,
        spokenResponse: buffer.toString(),
        data: {
          'alerts': snapshot.agriAlerts.length,
          'insights': snapshot.insights.length,
        },
        followUpSuggestions: [
          'Tell me more about first alert',
          'How to handle this?',
          'Dismiss alerts',
        ],
      );
    } catch (e) {
      return VoiceCommandResult(
        success: false,
        commandType: VoiceCommandType.alert,
        spokenResponse: "Error fetching alerts. Please try again.",
      );
    }
  }

  VoiceCommandResult _getHelpResponse() {
    return VoiceCommandResult(
      success: true,
      commandType: VoiceCommandType.help,
      spokenResponse: '''
You can ask me about:
Weather - Say "What's the weather?" or "Will it rain today?"
Irrigation - Say "Should I water my crops?" or "Irrigation needed?"
Prices - Say "What's the price of wheat?" or "Market rates"
Crops - Say "How are my crops doing?" or "Crop status"
Soil - Say "Check soil health" or "Fertilizer advice"
Tasks - Say "What should I do today?" or "Today's tasks"
Alerts - Say "Any alerts?" or "Show warnings"

You can speak in English, Hindi, or Marathi.
''',
      spokenResponseLocal: '''
तुम्ही मला विचारू शकता:
हवामान - "आजचे हवामान काय?"
सिंचन - "पिकांना पाणी द्यायचे का?"
भाव - "गव्हाचा भाव काय?"
पीक - "माझी पिके कशी आहेत?"
''',
      followUpSuggestions: [
        'What\'s the weather?',
        'Should I irrigate?',
        'Today\'s prices',
      ],
    );
  }

  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;

  void dispose() {
    _commandStreamController.close();
    _speechToText.stop();
    _flutterTts.stop();
  }
}

// Enums and Data Classes
enum VoiceCommandType {
  weather,
  irrigation,
  marketPrice,
  cropStatus,
  soilStatus,
  task,
  alert,
  help,
  unknown,
}

enum VoiceEventType {
  started,
  recognized,
  processed,
  stopped,
  error,
}

enum VoiceAction {
  navigate,
  setReminder,
  openCamera,
  showDetails,
  call,
}

class VoiceCommandEvent {
  final VoiceEventType type;
  final String message;
  final double? confidence;
  final VoiceCommandResult? result;

  VoiceCommandEvent({
    required this.type,
    required this.message,
    this.confidence,
    this.result,
  });
}

class VoiceCommandResult {
  final bool success;
  final VoiceCommandType commandType;
  final String spokenResponse;
  final String? spokenResponseLocal;
  final Map<String, dynamic>? data;
  final VoiceAction? action;
  final String? actionTarget;
  final List<String>? followUpSuggestions;

  VoiceCommandResult({
    required this.success,
    required this.commandType,
    required this.spokenResponse,
    this.spokenResponseLocal,
    this.data,
    this.action,
    this.actionTarget,
    this.followUpSuggestions,
  });
}
