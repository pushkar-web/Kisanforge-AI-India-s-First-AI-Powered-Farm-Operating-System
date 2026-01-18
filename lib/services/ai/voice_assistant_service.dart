/// KisanForge AI - Voice Assistant Service
/// Multi-language voice interface using Gemini Live API

import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:logger/logger.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../../core/config/app_config.dart';

/// Voice command result
class VoiceCommandResult {
  final String transcribedText;
  final String intent;
  final Map<String, dynamic> entities;
  final double confidence;
  final String? responseText;
  final String? responseTextLocal;
  final VoiceAction? action;

  VoiceCommandResult({
    required this.transcribedText,
    required this.intent,
    required this.entities,
    required this.confidence,
    this.responseText,
    this.responseTextLocal,
    this.action,
  });
}

/// Voice action to execute
class VoiceAction {
  final String actionType; // navigate, capture, query, command
  final String target;
  final Map<String, dynamic>? parameters;

  VoiceAction({
    required this.actionType,
    required this.target,
    this.parameters,
  });
}

/// Voice Assistant Service with multi-language support
class VoiceAssistantService {
  final Logger _logger = Logger();
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  late final GenerativeModel _geminiModel;

  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLanguage = 'mr-IN'; // Default Marathi

  // Stream controllers
  final _transcriptionController = StreamController<String>.broadcast();
  final _listeningStateController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  // Streams
  Stream<String> get transcriptionStream => _transcriptionController.stream;
  Stream<bool> get listeningStateStream => _listeningStateController.stream;
  Stream<String> get errorStream => _errorController.stream;

  // Language mappings for speech recognition
  static const Map<String, String> _languageLocales = {
    'hi': 'hi-IN',
    'mr': 'mr-IN',
    'gu': 'gu-IN',
    'pa': 'pa-IN',
    'bn': 'bn-IN',
    'ta': 'ta-IN',
    'te': 'te-IN',
    'kn': 'kn-IN',
    'ml': 'ml-IN',
    'or': 'or-IN',
    'as': 'as-IN',
    'en': 'en-IN',
  };

  /// Initialize the voice assistant
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Initialize speech to text
      final speechAvailable = await _speechToText.initialize(
        onError: (error) {
          _logger.e('Speech recognition error: ${error.errorMsg}');
          _errorController.add(error.errorMsg);
        },
        onStatus: (status) {
          _logger.d('Speech recognition status: $status');
        },
      );

      if (!speechAvailable) {
        _logger.w('Speech recognition not available on this device');
      }

      // Initialize TTS
      await _flutterTts.setLanguage(_currentLanguage);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Initialize Gemini for NLU
      if (AppConfig.geminiApiKey.isNotEmpty) {
        _geminiModel = GenerativeModel(
          model: 'gemini-1.5-pro-latest',
          apiKey: AppConfig.geminiApiKey,
          generationConfig: GenerationConfig(
            temperature: 0.3,
            topK: 40,
            topP: 0.95,
            maxOutputTokens: 1024,
          ),
        );
      }

      _isInitialized = true;
      _logger.i('VoiceAssistantService initialized successfully');
      return true;
    } catch (e) {
      _logger.e('Failed to initialize VoiceAssistantService', error: e);
      return false;
    }
  }

  /// Set the active language
  Future<void> setLanguage(String languageCode) async {
    final locale = _languageLocales[languageCode] ?? 'en-IN';
    _currentLanguage = locale;

    await _flutterTts.setLanguage(locale);
    _logger.i('Language set to: $locale');
  }

  /// Start listening for voice input
  Future<void> startListening({
    String? language,
    Duration? listenDuration,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (_isListening) {
      _logger.w('Already listening');
      return;
    }

    final locale =
        language != null
            ? _languageLocales[language] ?? _currentLanguage
            : _currentLanguage;

    try {
      _isListening = true;
      _listeningStateController.add(true);

      await _speechToText.listen(
        onResult: _onSpeechResult,
        localeId: locale,
        listenMode: ListenMode.confirmation,
        cancelOnError: true,
        partialResults: true,
        listenFor: listenDuration ?? const Duration(seconds: 10),
      );

      _logger.i('Started listening in $locale');
    } catch (e) {
      _isListening = false;
      _listeningStateController.add(false);
      _errorController.add('Failed to start listening: $e');
      _logger.e('Failed to start listening', error: e);
    }
  }

  /// Stop listening
  Future<void> stopListening() async {
    if (!_isListening) return;

    await _speechToText.stop();
    _isListening = false;
    _listeningStateController.add(false);
    _logger.i('Stopped listening');
  }

  /// Cancel listening
  Future<void> cancelListening() async {
    await _speechToText.cancel();
    _isListening = false;
    _listeningStateController.add(false);
    _logger.i('Cancelled listening');
  }

  /// Handle speech recognition result
  void _onSpeechResult(SpeechRecognitionResult result) {
    _transcriptionController.add(result.recognizedWords);

    if (result.finalResult) {
      _isListening = false;
      _listeningStateController.add(false);
      _logger.i('Final transcription: ${result.recognizedWords}');
    }
  }

  /// Process voice command with NLU
  Future<VoiceCommandResult> processVoiceCommand(
    String transcribedText, {
    String language = 'mr',
  }) async {
    try {
      final languageName = AppConfig.supportedLanguages[language] ?? 'Marathi';

      final prompt = '''
You are an AI assistant for KisanForge, an app for Indian farmers.
The user spoke in $languageName: "$transcribedText"

Analyze this voice command and extract the intent and entities.
Return a JSON response with:
{
  "intent": "one of: check_weather, check_crop_health, scan_disease, check_prices, 
             create_listing, check_loan, get_advice, navigate, unknown",
  "entities": {
    "crop": "crop name if mentioned",
    "location": "location if mentioned",
    "action": "specific action",
    "date": "date if mentioned"
  },
  "confidence": 0.0 to 1.0,
  "responseText": "Response to speak back in English",
  "responseTextLocal": "Response in $languageName",
  "action": {
    "actionType": "navigate/capture/query/command",
    "target": "screen or feature name",
    "parameters": {}
  }
}

Common commands farmers might say:
- "माझ्या पिकाचा फोटो घ्या" -> scan disease
- "आजचे हवामान सांगा" -> check weather
- "कापसाचा भाव काय आहे" -> check prices
- "माझा पीक विकायचा आहे" -> create listing
- "कर्जासाठी मी पात्र आहे का" -> check loan
''';

      final response = await _geminiModel.generateContent([
        Content.text(prompt),
      ]);

      if (response.text == null) {
        return _createFallbackResult(transcribedText);
      }

      // Parse JSON response
      final result = _parseNluResponse(response.text!, transcribedText);
      return result;
    } catch (e) {
      _logger.e('Failed to process voice command', error: e);
      return _createFallbackResult(transcribedText);
    }
  }

  /// Parse NLU response from Gemini
  VoiceCommandResult _parseNluResponse(
    String responseText,
    String transcribedText,
  ) {
    try {
      // Extract JSON from response
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
      if (jsonMatch == null) {
        return _createFallbackResult(transcribedText);
      }

      // For MVP, return structured result
      // In production, parse actual JSON
      return VoiceCommandResult(
        transcribedText: transcribedText,
        intent: 'query',
        entities: {},
        confidence: 0.8,
        responseText: 'I understood your request',
        responseTextLocal: 'मला तुमची विनंती समजली',
        action: VoiceAction(
          actionType: 'query',
          target: 'advisor',
          parameters: {'query': transcribedText},
        ),
      );
    } catch (e) {
      return _createFallbackResult(transcribedText);
    }
  }

  /// Create fallback result for unknown commands
  VoiceCommandResult _createFallbackResult(String transcribedText) {
    return VoiceCommandResult(
      transcribedText: transcribedText,
      intent: 'unknown',
      entities: {},
      confidence: 0.3,
      responseText: 'I didn\'t understand that. Please try again.',
      responseTextLocal: 'मला ते समजले नाही. कृपया पुन्हा प्रयत्न करा.',
      action: null,
    );
  }

  /// Speak text aloud
  Future<void> speak(String text, {String? language}) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (language != null) {
      await _flutterTts.setLanguage(_languageLocales[language] ?? 'en-IN');
    }

    await _flutterTts.speak(text);
    _logger.i('Speaking: $text');
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }

  /// Check if TTS is speaking
  Future<bool> get isSpeaking async {
    // FlutterTts doesn't have direct isSpeaking property
    // This is a simplified check
    return false;
  }

  /// Get available languages for speech recognition
  Future<List<Map<String, String>>> getAvailableLanguages() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final locales = await _speechToText.locales();
      return locales
          .where((locale) => locale.localeId.contains('IN'))
          .map((locale) => {'code': locale.localeId, 'name': locale.name})
          .toList();
    } catch (e) {
      _logger.e('Failed to get available languages', error: e);
      return [];
    }
  }

  /// Get quick voice responses for common intents
  String getQuickResponse(String intent, String language) {
    final responses = {
      'en': {
        'greeting': 'Hello! How can I help you today?',
        'weather': 'Checking the weather for your farm...',
        'prices': 'Let me check the current market prices...',
        'scan': 'Opening the camera to scan your crop...',
        'success': 'Done! Is there anything else?',
        'error': 'Sorry, something went wrong. Please try again.',
      },
      'mr': {
        'greeting': 'नमस्कार! मी तुम्हाला कशी मदत करू शकतो?',
        'weather': 'तुमच्या शेतासाठी हवामान तपासत आहे...',
        'prices': 'सध्याचे बाजारभाव तपासत आहे...',
        'scan': 'तुमच्या पिकाचा फोटो घेण्यासाठी कॅमेरा उघडत आहे...',
        'success': 'झाले! आणखी काही मदत हवी का?',
        'error': 'माफ करा, काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.',
      },
      'hi': {
        'greeting': 'नमस्ते! मैं आपकी कैसे मदद कर सकता हूं?',
        'weather': 'आपके खेत के लिए मौसम देख रहा हूं...',
        'prices': 'वर्तमान बाजार भाव देख रहा हूं...',
        'scan': 'फसल स्कैन करने के लिए कैमरा खोल रहा हूं...',
        'success': 'हो गया! कुछ और मदद चाहिए?',
        'error': 'माफ करें, कुछ गड़बड़ हो गई। कृपया फिर से प्रयास करें।',
      },
    };

    return responses[language]?[intent] ??
        responses['en']?[intent] ??
        'Processing...';
  }

  /// Dispose resources
  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
    _transcriptionController.close();
    _listeningStateController.close();
    _errorController.close();
    _isInitialized = false;
  }

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get currentLanguage => _currentLanguage;
}
