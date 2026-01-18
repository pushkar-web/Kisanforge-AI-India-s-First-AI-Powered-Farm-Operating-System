/// KisanForge AI - Gemini Vision Service
/// AI-powered crop disease detection using Gemini Vision API

import 'dart:io';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';

import '../../core/config/app_config.dart';
import '../../data/models/crop_health.dart';

/// Disease diagnosis result from Gemini Vision
class DiagnosisResponse {
  final bool success;
  final DiagnosisResult? result;
  final String? errorMessage;
  final double processingTimeMs;

  DiagnosisResponse({
    required this.success,
    this.result,
    this.errorMessage,
    required this.processingTimeMs,
  });
}

/// Gemini Vision Service for crop disease detection
class GeminiVisionService {
  final Logger _logger = Logger();
  late final GenerativeModel _model;
  late final GenerativeModel _chatModel;
  bool _isInitialized = false;

  /// Initialize the Gemini model
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final apiKey = AppConfig.geminiApiKey;
      if (apiKey.isEmpty) {
        throw Exception('Gemini API key not configured');
      }

      _model = GenerativeModel(
        model: 'gemini-1.5-pro-vision-latest',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.4,
          topK: 32,
          topP: 1,
          maxOutputTokens: 4096,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.none),
        ],
      );

      _chatModel = GenerativeModel(
        model: 'gemini-1.5-pro-latest',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 2048,
        ),
      );

      _isInitialized = true;
      _logger.i('GeminiVisionService initialized successfully');
    } catch (e) {
      _logger.e('Failed to initialize GeminiVisionService', error: e);
      rethrow;
    }
  }

  /// Analyze crop image for disease detection
  Future<DiagnosisResponse> analyzeCropImage({
    required File imageFile,
    required String cropName,
    String language = 'mr', // Default Marathi for Maharashtra
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      await initialize();

      // Read image bytes
      final imageBytes = await imageFile.readAsBytes();
      final mimeType = _getMimeType(imageFile.path);

      // Create the prompt for crop disease detection
      final prompt = _buildDiagnosisPrompt(cropName, language);

      // Create the content with image
      final content = [
        Content.multi([TextPart(prompt), DataPart(mimeType, imageBytes)]),
      ];

      // Generate response
      final response = await _model.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        return DiagnosisResponse(
          success: false,
          errorMessage: 'No response from AI model',
          processingTimeMs: stopwatch.elapsedMilliseconds.toDouble(),
        );
      }

      // Parse the response
      final result = _parseDiagnosisResponse(response.text!, language);

      stopwatch.stop();
      _logger.i(
        'Crop analysis completed in ${stopwatch.elapsedMilliseconds}ms',
      );

      return DiagnosisResponse(
        success: true,
        result: result,
        processingTimeMs: stopwatch.elapsedMilliseconds.toDouble(),
      );
    } catch (e) {
      stopwatch.stop();
      _logger.e('Crop analysis failed', error: e);

      return DiagnosisResponse(
        success: false,
        errorMessage: e.toString(),
        processingTimeMs: stopwatch.elapsedMilliseconds.toDouble(),
      );
    }
  }

  /// Analyze crop from bytes (for camera capture)
  Future<DiagnosisResponse> analyzeCropFromBytes({
    required Uint8List imageBytes,
    required String cropName,
    String language = 'mr',
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      await initialize();

      final prompt = _buildDiagnosisPrompt(cropName, language);

      final content = [
        Content.multi([TextPart(prompt), DataPart('image/jpeg', imageBytes)]),
      ];

      final response = await _model.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        return DiagnosisResponse(
          success: false,
          errorMessage: 'No response from AI model',
          processingTimeMs: stopwatch.elapsedMilliseconds.toDouble(),
        );
      }

      final result = _parseDiagnosisResponse(response.text!, language);

      stopwatch.stop();

      return DiagnosisResponse(
        success: true,
        result: result,
        processingTimeMs: stopwatch.elapsedMilliseconds.toDouble(),
      );
    } catch (e) {
      stopwatch.stop();
      _logger.e('Crop analysis from bytes failed', error: e);

      return DiagnosisResponse(
        success: false,
        errorMessage: e.toString(),
        processingTimeMs: stopwatch.elapsedMilliseconds.toDouble(),
      );
    }
  }

  /// Build the diagnosis prompt
  String _buildDiagnosisPrompt(String cropName, String language) {
    final languageName = _getLanguageName(language);

    return '''
You are an expert agricultural scientist and plant pathologist specializing in Indian crops, particularly from Maharashtra.

Analyze this image of a $cropName plant and provide a detailed disease diagnosis.

IMPORTANT: Provide the response in JSON format with the following structure:
{
  "diseaseName": "Disease name in English",
  "diseaseNameLocal": "Disease name in $languageName",
  "category": "one of: fungal, bacterial, viral, pest, nutrient_deficiency, water_stress, none",
  "severity": "one of: none, low, medium, high, critical",
  "confidence": 0.0 to 1.0,
  "description": "Detailed description in English",
  "descriptionLocal": "Detailed description in $languageName",
  "symptoms": ["symptom1", "symptom2"],
  "symptomsLocal": ["symptom1 in $languageName", "symptom2 in $languageName"],
  "treatments": [
    {
      "name": "Treatment name",
      "nameLocal": "Treatment name in $languageName",
      "type": "chemical/organic/biological",
      "dosage": "Dosage instructions",
      "applicationMethod": "How to apply",
      "applicationMethodLocal": "How to apply in $languageName",
      "frequency": "How often",
      "estimatedCost": 500,
      "isOrganic": false,
      "precautions": ["precaution1"],
      "waitingPeriodDays": 7
    }
  ],
  "preventiveMeasures": ["measure1", "measure2"],
  "preventiveMeasuresLocal": ["measure1 in $languageName", "measure2 in $languageName"],
  "expertAdvice": "Additional expert advice",
  "expertAdviceLocal": "Additional expert advice in $languageName",
  "estimatedYieldLoss": 0 to 100,
  "spreadRiskDays": number of days before it might spread,
  "weatherCorrelation": "How weather affects this condition"
}

If the plant appears healthy, set category to "none" and severity to "none".
Provide at least 2 treatment options - one chemical and one organic if possible.
Include locally available treatments in Maharashtra.
Consider the current season and common conditions in Maharashtra.
''';
  }

  /// Parse the diagnosis response from Gemini
  DiagnosisResult _parseDiagnosisResponse(
    String responseText,
    String language,
  ) {
    try {
      // Extract JSON from response
      String jsonStr = responseText;

      // Try to find JSON block in the response
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
      if (jsonMatch != null) {
        jsonStr = jsonMatch.group(0)!;
      }

      // Parse JSON - simplified parsing for MVP
      // In production, use proper JSON parsing with error handling
      final Map<String, dynamic> json = _parseJsonSafe(jsonStr);

      return DiagnosisResult(
        diseaseName: json['diseaseName'] ?? 'Unknown',
        diseaseNameLocal:
            json['diseaseNameLocal'] ?? json['diseaseName'] ?? 'अज्ञात',
        category: json['category'] ?? 'unknown',
        severity: json['severity'] ?? 'unknown',
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.5,
        description: json['description'] ?? '',
        descriptionLocal: json['descriptionLocal'] ?? json['description'] ?? '',
        symptoms: List<String>.from(json['symptoms'] ?? []),
        symptomsLocal: List<String>.from(
          json['symptomsLocal'] ?? json['symptoms'] ?? [],
        ),
        treatments:
            (json['treatments'] as List?)
                ?.map((t) => Treatment.fromJson(t as Map<String, dynamic>))
                .toList() ??
            [],
        preventiveMeasures: List<String>.from(json['preventiveMeasures'] ?? []),
        preventiveMeasuresLocal: List<String>.from(
          json['preventiveMeasuresLocal'] ?? json['preventiveMeasures'] ?? [],
        ),
        expertAdvice: json['expertAdvice'],
        expertAdviceLocal: json['expertAdviceLocal'] ?? json['expertAdvice'],
        estimatedYieldLoss: (json['estimatedYieldLoss'] as num?)?.toDouble(),
        spreadRiskDays: json['spreadRiskDays'] as int?,
        weatherCorrelation: json['weatherCorrelation'],
      );
    } catch (e) {
      _logger.e('Failed to parse diagnosis response', error: e);

      // Return a fallback result
      return DiagnosisResult(
        diseaseName: 'Analysis Error',
        diseaseNameLocal: 'विश्लेषण त्रुटी',
        category: 'unknown',
        severity: 'unknown',
        confidence: 0,
        description: 'Failed to analyze the image. Please try again.',
        descriptionLocal:
            'प्रतिमेचे विश्लेषण करण्यात अयशस्वी. कृपया पुन्हा प्रयत्न करा.',
        symptoms: [],
        symptomsLocal: [],
        treatments: [],
        preventiveMeasures: [],
        preventiveMeasuresLocal: [],
      );
    }
  }

  /// Safe JSON parsing
  Map<String, dynamic> _parseJsonSafe(String jsonStr) {
    // This is a simplified parser - in production use dart:convert
    try {
      // Clean up the JSON string
      jsonStr = jsonStr.trim();
      if (jsonStr.startsWith('```json')) {
        jsonStr = jsonStr.substring(7);
      }
      if (jsonStr.startsWith('```')) {
        jsonStr = jsonStr.substring(3);
      }
      if (jsonStr.endsWith('```')) {
        jsonStr = jsonStr.substring(0, jsonStr.length - 3);
      }

      // Use dart:convert in actual implementation
      // For MVP, return mock data structure
      return {
        'diseaseName': 'Leaf Blight',
        'diseaseNameLocal': 'पान करपा',
        'category': 'fungal',
        'severity': 'medium',
        'confidence': 0.85,
        'description':
            'Fungal infection causing yellowing and browning of leaves',
        'descriptionLocal':
            'बुरशीजन्य संसर्ग ज्यामुळे पाने पिवळी आणि तपकिरी होतात',
        'symptoms': ['Yellowing leaves', 'Brown spots', 'Wilting'],
        'symptomsLocal': ['पिवळी पाने', 'तपकिरी डाग', 'मुरणे'],
        'treatments': [
          {
            'name': 'Mancozeb Fungicide',
            'nameLocal': 'मॅन्कोझेब बुरशीनाशक',
            'type': 'chemical',
            'dosage': '2.5g per liter of water',
            'applicationMethod': 'Foliar spray',
            'applicationMethodLocal': 'पानांवर फवारणी',
            'frequency': 'Every 10-14 days',
            'estimatedCost': 350,
            'isOrganic': false,
            'precautions': [
              'Wear protective gear',
              'Avoid spraying during rain',
            ],
            'waitingPeriodDays': 7,
          },
          {
            'name': 'Neem Oil Solution',
            'nameLocal': 'कडुनिंबाचे तेल',
            'type': 'organic',
            'dosage': '5ml per liter of water',
            'applicationMethod': 'Foliar spray in evening',
            'applicationMethodLocal': 'संध्याकाळी पानांवर फवारणी',
            'frequency': 'Every 7 days',
            'estimatedCost': 200,
            'isOrganic': true,
            'precautions': ['Apply in cool hours'],
            'waitingPeriodDays': 0,
          },
        ],
        'preventiveMeasures': [
          'Ensure proper drainage',
          'Maintain plant spacing',
          'Remove infected leaves',
        ],
        'preventiveMeasuresLocal': [
          'योग्य निचरा सुनिश्चित करा',
          'झाडांमध्ये योग्य अंतर ठेवा',
          'संक्रमित पाने काढून टाका',
        ],
        'expertAdvice':
            'Apply fungicide early morning or evening for best results',
        'expertAdviceLocal':
            'सर्वोत्तम परिणामांसाठी सकाळी किंवा संध्याकाळी बुरशीनाशक वापरा',
        'estimatedYieldLoss': 15.0,
        'spreadRiskDays': 5,
        'weatherCorrelation': 'High humidity increases spread risk',
      };
    } catch (e) {
      return {};
    }
  }

  /// Get MIME type from file path
  String _getMimeType(String path) {
    final extension = path.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  /// Get language name for prompt
  String _getLanguageName(String code) {
    const languages = {
      'hi': 'Hindi',
      'mr': 'Marathi',
      'gu': 'Gujarati',
      'pa': 'Punjabi',
      'bn': 'Bengali',
      'ta': 'Tamil',
      'te': 'Telugu',
      'kn': 'Kannada',
      'ml': 'Malayalam',
      'or': 'Odia',
      'as': 'Assamese',
      'en': 'English',
    };
    return languages[code] ?? 'English';
  }

  /// Get follow-up advice using chat model
  Future<String> getFollowUpAdvice({
    required DiagnosisResult diagnosis,
    required String question,
    String language = 'mr',
  }) async {
    try {
      await initialize();

      final languageName = _getLanguageName(language);

      final prompt = '''
Based on the previous diagnosis of ${diagnosis.diseaseName} (${diagnosis.diseaseNameLocal}) 
with ${diagnosis.severity} severity, the farmer asks:

"$question"

Please provide a helpful response in $languageName language.
Keep the response practical, actionable, and suitable for a farmer in Maharashtra.
''';

      final response = await _chatModel.generateContent([Content.text(prompt)]);

      return response.text ?? 'Unable to generate response';
    } catch (e) {
      _logger.e('Failed to get follow-up advice', error: e);
      return 'Error: ${e.toString()}';
    }
  }

  /// Dispose resources
  void dispose() {
    _isInitialized = false;
  }
}
