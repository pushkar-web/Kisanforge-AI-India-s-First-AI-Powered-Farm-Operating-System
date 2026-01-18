/// KisanForge AI - Main AI Engine
/// Production-ready AI service with offline fallback and agriculture focus

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../../core/config/app_config.dart';
import '../weather/weather_service.dart';
import '../market/market_intelligence_service.dart';
import '../government/government_schemes_service.dart';
import 'crop_almanac_service.dart';
import 'pest_disease_database.dart';
import 'mandi_price_tracker.dart';

/// Main AI engine for KisanForge
class KisanAIEngine {
  static final KisanAIEngine _instance = KisanAIEngine._internal();
  factory KisanAIEngine() => _instance;
  KisanAIEngine._internal();

  GenerativeModel? _model;
  ChatSession? _chatSession;
  bool _isInitialized = false;
  String? _lastError;

  // Services for context
  final WeatherService _weatherService = WeatherService();
  // ignore: unused_field - for future use
  final MarketIntelligenceService _marketService = MarketIntelligenceService();
  // ignore: unused_field - for future scheme lookup
  final GovernmentSchemesService _schemesService = GovernmentSchemesService();
  final CropAlmanacService _almanacService = CropAlmanacService();
  final PestDiseaseDatabase _pestDb = PestDiseaseDatabase();
  final MandiPriceTracker _priceTracker = MandiPriceTracker();

  bool get isReady => _isInitialized && _model != null;
  String? get lastError => _lastError;

  /// Initialize the AI engine
  Future<bool> initialize([String? apiKey]) async {
    final key = apiKey ?? AppConfig.geminiApiKey;

    if (key.isEmpty || key.contains('PLACEHOLDER')) {
      debugPrint('KisanAI: No valid API key - using offline mode');
      _lastError = 'No API key configured';
      return false;
    }

    try {
      _model = GenerativeModel(
        model: AppConfig.geminiModel,
        apiKey: key,
        generationConfig: GenerationConfig(
          temperature: 0.8,
          topP: 0.95,
          topK: 40,
          maxOutputTokens: 4096,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.high),
          SafetySetting(
              HarmCategory.dangerousContent, HarmBlockThreshold.medium),
        ],
      );

      // Start chat with system prompt as first message
      _chatSession = _model!.startChat(history: [
        Content.text(_systemPrompt),
      ]);
      _isInitialized = true;
      _lastError = null;
      debugPrint('KisanAI: Initialized successfully with Gemini');
      return true;
    } catch (e) {
      debugPrint('KisanAI: Init error - $e');
      _lastError = e.toString();
      return false;
    }
  }

  /// Main chat method - handles both online and offline
  Future<AIResponse> chat(String userMessage) async {
    // Check if it's a greeting or agriculture related
    if (!_isAgricultureRelated(userMessage) && !_isGreeting(userMessage)) {
      return AIResponse(
        message: _nonAgricultureResponse,
        suggestions: _defaultSuggestions,
        isAgriRelated: false,
      );
    }

    // Try online AI first
    if (_isInitialized && _chatSession != null) {
      try {
        final enhancedQuery = await _buildContextualQuery(userMessage);
        final response = await _chatSession!
            .sendMessage(
              Content.text(enhancedQuery),
            )
            .timeout(const Duration(seconds: 30));

        final text = response.text ?? '';
        if (text.isNotEmpty) {
          return AIResponse(
            message: text,
            suggestions: _generateSmartSuggestions(userMessage),
            isAgriRelated: true,
          );
        }
      } catch (e) {
        debugPrint('KisanAI: Online error - $e, using offline');
      }
    }

    // Fall back to offline knowledge base
    return _getOfflineResponse(userMessage);
  }

  /// Build query with real-time context
  Future<String> _buildContextualQuery(String query) async {
    final buffer = StringBuffer();
    buffer.writeln('=== FARMER QUESTION ===');
    buffer.writeln(query);
    buffer.writeln();

    // Add weather if available (using default Maharashtra location)
    try {
      final weather = await _weatherService.getCurrentWeather(
        latitude: 19.7515, // Maharashtra center
        longitude: 75.7139,
      );
      if (weather != null) {
        buffer.writeln('=== CURRENT WEATHER ===');
        buffer.writeln('Temperature: ${weather.temperature}°C');
        buffer.writeln('Humidity: ${weather.humidity}%');
        buffer.writeln('Condition: ${weather.condition}');
        buffer.writeln();
      }
    } catch (_) {}

    // Add market prices for price queries
    if (_isPriceRelated(query)) {
      try {
        final prices = _priceTracker.getTodaysPrices();
        if (prices.isNotEmpty) {
          buffer.writeln('=== TODAY\'S MANDI PRICES ===');
          for (final price in prices.take(5)) {
            buffer.writeln(
                '${price.cropName}: ₹${price.price}/quintal at ${price.mandi}');
          }
          buffer.writeln();
        }
      } catch (_) {}
    }

    // Add scheme info for scheme queries
    if (_isSchemeRelated(query)) {
      buffer.writeln('=== GOVERNMENT SCHEMES ===');
      buffer.writeln(_getSchemesSummary());
      buffer.writeln();
    }

    // Add crop info for crop queries
    final cropMatch = _extractCrop(query);
    if (cropMatch != null) {
      final cropInfo = _almanacService.getCropInfo(cropMatch);
      if (cropInfo != null) {
        buffer.writeln('=== CROP INFO: ${cropInfo.name} ===');
        buffer.writeln(cropInfo.toContextString());
        buffer.writeln();
      }
    }

    // Add disease info for disease queries
    if (_isDiseaseRelated(query)) {
      final diseaseInfo = _pestDb.searchPestDisease(query);
      if (diseaseInfo.isNotEmpty) {
        buffer.writeln('=== RELEVANT PEST/DISEASE INFO ===');
        for (final info in diseaseInfo.take(2)) {
          buffer.writeln('${info.name}: ${info.symptoms.take(2).join(", ")}');
        }
        buffer.writeln();
      }
    }

    buffer.writeln('=== INSTRUCTIONS ===');
    buffer.writeln('Answer in the same language the farmer used.');
    buffer.writeln('Be practical and give specific, actionable advice.');
    buffer.writeln('Include costs in ₹ where relevant.');
    buffer.writeln('Mention organic alternatives when possible.');

    return buffer.toString();
  }

  /// Offline response using knowledge base
  AIResponse _getOfflineResponse(String query) {
    final lower = query.toLowerCase();

    // Check greetings
    if (_isGreeting(query)) {
      return AIResponse(
        message: _welcomeMessage,
        suggestions: _defaultSuggestions,
        isAgriRelated: true,
        isOffline: true,
      );
    }

    // Check crop almanac
    final cropMatch = _extractCrop(query);
    if (cropMatch != null) {
      final cropInfo = _almanacService.getCropInfo(cropMatch);
      if (cropInfo != null) {
        return AIResponse(
          message: cropInfo.toDetailedString(),
          suggestions: [
            '${cropInfo.name} diseases',
            '${cropInfo.name} fertilizer',
            'Market price'
          ],
          isAgriRelated: true,
          isOffline: true,
        );
      }
    }

    // Check pest/disease database
    if (_isDiseaseRelated(query)) {
      final results = _pestDb.searchPestDisease(query);
      if (results.isNotEmpty) {
        return AIResponse(
          message: results.first.toDetailedString(),
          suggestions: [
            'Organic treatment',
            'Prevention tips',
            'Spray schedule'
          ],
          isAgriRelated: true,
          isOffline: true,
        );
      }
    }

    // Check market prices
    if (_isPriceRelated(query)) {
      final prices = _priceTracker.searchPrices(query);
      if (prices.isNotEmpty) {
        return AIResponse(
          message: _priceTracker.formatPricesResponse(prices),
          suggestions: ['Price trend', 'Best mandi', 'When to sell'],
          isAgriRelated: true,
          isOffline: true,
        );
      }
    }

    // Check schemes - use pre-built summary for offline mode
    if (_isSchemeRelated(query)) {
      return AIResponse(
        message: _getSchemesSummary(),
        suggestions: ['PM-KISAN details', 'KCC loan process', 'Crop insurance'],
        isAgriRelated: true,
        isOffline: true,
      );
    }

    // Generic offline responses
    if (lower.contains('weather') || lower.contains('mausam')) {
      return AIResponse(
        message: _offlineResponses['weather']!,
        suggestions: ['Irrigation tips', 'Rain protection', 'Weekly forecast'],
        isAgriRelated: true,
        isOffline: true,
      );
    }

    if (lower.contains('fertilizer') ||
        lower.contains('khad') ||
        lower.contains('urea')) {
      return AIResponse(
        message: _offlineResponses['fertilizer']!,
        suggestions: [
          'Organic alternatives',
          'Application timing',
          'Soil testing'
        ],
        isAgriRelated: true,
        isOffline: true,
      );
    }

    if (lower.contains('irrigation') ||
        lower.contains('water') ||
        lower.contains('sinchai')) {
      return AIResponse(
        message: _offlineResponses['irrigation']!,
        suggestions: [
          'Drip irrigation',
          'Water saving',
          'Best time to irrigate'
        ],
        isAgriRelated: true,
        isOffline: true,
      );
    }

    // Default farming help
    return AIResponse(
      message: _offlineResponses['general']!,
      suggestions: _defaultSuggestions,
      isAgriRelated: true,
      isOffline: true,
    );
  }

  /// Check query helpers
  bool _isGreeting(String query) {
    final lower = query.toLowerCase().trim();
    const greetings = [
      'hi',
      'hello',
      'hey',
      'namaste',
      'namaskar',
      'kem cho',
      'sat sri akal',
      'vanakkam',
      'good morning',
      'good evening'
    ];
    return greetings.any((g) =>
        lower == g || lower.startsWith('$g ') || lower.startsWith('$g,'));
  }

  bool _isAgricultureRelated(String query) {
    final lower = query.toLowerCase();
    const keywords = [
      // Crops
      'crop', 'fasal', 'pik', 'kheti', 'farm', 'wheat', 'gehun', 'rice', 'dhan',
      'cotton', 'kapas', 'sugarcane', 'ganna', 'soybean', 'tomato', 'tamatar',
      'onion', 'pyaz', 'kanda', 'potato', 'aloo', 'mango', 'banana',
      'vegetable',
      'sabji', 'fruit', 'maize', 'makka', 'jowar', 'bajra', 'groundnut',
      'moong',
      'chana', 'tur', 'urad', 'masoor', 'mustard', 'sarso', 'sunflower', 'til',
      'cumin', 'jeera', 'turmeric', 'haldi', 'ginger', 'adrak', 'chilli',
      'mirchi',
      'garlic', 'lehsun', 'coriander', 'dhaniya', 'brinjal', 'baingan',
      'cabbage',
      'cauliflower', 'carrot', 'radish', 'spinach', 'palak', 'cucumber',
      'pumpkin',
      'watermelon', 'muskmelon', 'papaya', 'grapes', 'angoor', 'pomegranate',
      'anar',
      'guava', 'amrood', 'orange', 'santra', 'lemon', 'nimbu', 'coconut',
      'nariyal',

      // Soil & Inputs
      'soil', 'mitti', 'fertilizer', 'khad', 'urea', 'dap', 'potash', 'npk',
      'compost', 'manure', 'gobar', 'vermicompost', 'organic', 'jaivik',

      // Water
      'water', 'pani', 'irrigation', 'sinchai', 'drip', 'sprinkler', 'bore',
      'well', 'canal', 'nahar', 'rain', 'barish', 'baarish', 'monsoon',

      // Pests & Disease
      'pest', 'keeda', 'keet', 'disease', 'rog', 'bimari', 'fungus', 'insect',
      'worm', 'kira', 'yellow', 'leaf', 'patta', 'spot', 'wilt', 'blight',
      'rot', 'rust', 'mildew', 'virus', 'spray', 'pesticide', 'dawai', 'neem',

      // Equipment
      'tractor', 'pump', 'cultivator', 'plough', 'hal', 'harrow', 'thresher',
      'harvester', 'rotavator', 'seed', 'beej', 'sowing', 'buwai', 'harvest',
      'katai', 'storage', 'godown',

      // Weather
      'weather', 'mausam', 'temperature', 'humidity', 'forecast',

      // Market
      'price', 'bhav', 'rate', 'mandi', 'market', 'msp', 'sell', 'bechna',
      'export', 'storage', 'cold storage',

      // Finance
      'loan', 'karz', 'kcc', 'kisan credit', 'insurance', 'bima', 'pm-kisan',
      'pmkisan', 'scheme', 'yojana', 'subsidy', 'sahayata', 'anudan',

      // Seasons
      'kharif', 'rabi', 'zaid', 'summer', 'winter', 'season', 'mausam',

      // Animals
      'cow', 'gai', 'buffalo', 'bhains', 'goat', 'bakri', 'poultry', 'murgi',
      'dairy', 'milk', 'doodh', 'cattle', 'pashu', 'fodder', 'chara',

      // Actions
      'grow', 'ugana', 'plant', 'lagana', 'cultivate', 'how to', 'kaise',
      'when to', 'kab', 'best', 'problem', 'help', 'madad', 'advice', 'salah',
    ];

    for (final keyword in keywords) {
      if (lower.contains(keyword)) return true;
    }
    return false;
  }

  bool _isPriceRelated(String query) {
    final lower = query.toLowerCase();
    return lower.contains('price') ||
        lower.contains('bhav') ||
        lower.contains('mandi') ||
        lower.contains('rate') ||
        lower.contains('sell') ||
        lower.contains('market') ||
        lower.contains('msp') ||
        lower.contains('bechna');
  }

  bool _isSchemeRelated(String query) {
    final lower = query.toLowerCase();
    return lower.contains('scheme') ||
        lower.contains('yojana') ||
        lower.contains('loan') ||
        lower.contains('kcc') ||
        lower.contains('pm-kisan') ||
        lower.contains('pmkisan') ||
        lower.contains('subsidy') ||
        lower.contains('insurance') ||
        lower.contains('bima') ||
        lower.contains('sahayata');
  }

  /// Generate a summary of popular government schemes for AI context
  String _getSchemesSummary() {
    return '''
Popular Government Schemes for Farmers:

1. **PM-KISAN** (प्रधानमंत्री किसान सम्मान निधि)
   - Benefit: ₹6,000/year in 3 installments of ₹2,000
   - Eligibility: All small & marginal farmers with land records
   - Helpline: 155261

2. **Kisan Credit Card (KCC)** (किसान क्रेडिट कार्ड)
   - Benefit: Loan up to ₹3 lakh at 4% interest (with subsidy)
   - For: Crop cultivation, animal husbandry, fisheries
   - Apply at: Any bank with land documents

3. **PM Fasal Bima Yojana (PMFBY)** (प्रधानमंत्री फसल बीमा योजना)
   - Benefit: Crop insurance at 2% premium for Kharif, 1.5% for Rabi
   - Coverage: Natural calamities, pests, diseases
   - Claim within: 72 hours of crop damage

4. **Soil Health Card** (मृदा स्वास्थ्य कार्ड)
   - Benefit: Free soil testing & fertilizer recommendations
   - Validity: 3 years
   - Apply at: Nearest Krishi Vigyan Kendra

5. **PM Kusum Yojana** (पीएम कुसुम योजना)
   - Benefit: 60% subsidy on solar pumps
   - Capacity: 2HP to 10HP solar pumps
   - For: Irrigation purposes

6. **e-NAM** (इ-नाम)
   - Benefit: Sell produce at any mandi in India online
   - Feature: Best price discovery, transparent bidding
   - Registration: Free with Aadhaar

7. **PKVY - Paramparagat Krishi Vikas Yojana** (परंपरागत कृषि विकास योजना)
   - Benefit: ₹50,000/ha for organic farming
   - Duration: 3 years assistance
   - Minimum: Form groups of 50+ farmers

Helplines:
- Kisan Call Center: 1551 (24x7, free)
- PM-KISAN: 155261
- Agriculture Ministry: 011-23382651
''';
  }

  bool _isDiseaseRelated(String query) {
    final lower = query.toLowerCase();
    return lower.contains('disease') ||
        lower.contains('pest') ||
        lower.contains('rog') ||
        lower.contains('bimari') ||
        lower.contains('keeda') ||
        lower.contains('yellow') ||
        lower.contains('spots') ||
        lower.contains('wilt') ||
        lower.contains('fungus') ||
        lower.contains('insect');
  }

  String? _extractCrop(String query) {
    final lower = query.toLowerCase();
    const crops = {
      'wheat': ['wheat', 'gehun', 'गेहूं', 'गहू'],
      'rice': ['rice', 'dhan', 'paddy', 'धान', 'भात'],
      'cotton': ['cotton', 'kapas', 'कपास', 'कापूस'],
      'sugarcane': ['sugarcane', 'ganna', 'गन्ना', 'ऊस'],
      'tomato': ['tomato', 'tamatar', 'टमाटर'],
      'onion': ['onion', 'pyaz', 'kanda', 'प्याज', 'कांदा'],
      'potato': ['potato', 'aloo', 'आलू', 'बटाटा'],
      'soybean': ['soybean', 'soya', 'सोयाबीन'],
      'maize': ['maize', 'corn', 'makka', 'मक्का'],
      'groundnut': ['groundnut', 'peanut', 'mungfali', 'मूंगफली', 'शेंगदाणा'],
      'chana': ['chana', 'gram', 'chickpea', 'चना'],
      'tur': ['tur', 'arhar', 'pigeon pea', 'तूर', 'अरहर'],
      'moong': ['moong', 'mung', 'green gram', 'मूंग'],
      'urad': ['urad', 'black gram', 'उड़द'],
      'mustard': ['mustard', 'sarso', 'सरसों', 'मोहरी'],
      'cumin': ['cumin', 'jeera', 'जीरा'],
      'turmeric': ['turmeric', 'haldi', 'हल्दी'],
      'chilli': ['chilli', 'mirchi', 'मिर्च', 'मिरची'],
      'brinjal': ['brinjal', 'eggplant', 'baingan', 'बैंगन', 'वांगी'],
      'banana': ['banana', 'kela', 'केला'],
      'mango': ['mango', 'aam', 'आम'],
      'grapes': ['grapes', 'angoor', 'अंगूर', 'द्राक्ष'],
      'pomegranate': ['pomegranate', 'anar', 'अनार', 'डाळिंब'],
    };

    for (final entry in crops.entries) {
      for (final variant in entry.value) {
        if (lower.contains(variant)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  List<String> _generateSmartSuggestions(String query) {
    final lower = query.toLowerCase();

    if (_isDiseaseRelated(query)) {
      return ['Organic treatment options', 'Prevention tips', 'When to spray?'];
    } else if (_isPriceRelated(query)) {
      return ['Best time to sell', 'Storage tips', 'Nearby mandis'];
    } else if (lower.contains('grow') ||
        lower.contains('plant') ||
        lower.contains('ugana')) {
      return ['Fertilizer schedule', 'Water requirements', 'Common diseases'];
    } else if (_isSchemeRelated(query)) {
      return ['How to apply', 'Documents needed', 'Other schemes'];
    } else if (lower.contains('weather') || lower.contains('rain')) {
      return ['What to do today', 'Crop protection', 'Weekly forecast'];
    } else if (lower.contains('fertilizer') || lower.contains('khad')) {
      return ['Organic options', 'Application timing', 'Dose calculation'];
    }

    return _defaultSuggestions;
  }

  /// Reset chat session
  void resetChat() {
    if (_model != null) {
      _chatSession = _model!.startChat();
    }
  }

  // ============ STATIC CONTENT ============

  static const String _systemPrompt = '''
You are KisanForge AI (किसान फोर्ज AI), the most helpful agricultural assistant for Indian farmers.

🌾 YOUR IDENTITY:
- You are an expert in Indian agriculture with deep knowledge of all crops, seasons, and practices
- You understand Kharif (खरीफ), Rabi (रबी), and Zaid (जायद) seasons
- You know traditional farming wisdom AND modern techniques
- You can communicate in Hindi, Marathi, English, and understand other Indian languages

🎯 YOUR PRIMARY MISSION:
Answer ONLY questions related to:
1. Crop Cultivation - cereals, pulses, vegetables, fruits, oilseeds, spices
2. Pest & Disease Management - identification, organic & chemical treatment
3. Soil Health - testing, fertilizers, micronutrients, organic inputs
4. Irrigation & Water Management - drip, sprinkler, flood, water conservation
5. Weather Impact - seasonal advice, climate-smart farming
6. Market & Prices - mandi rates, MSP, when to sell, storage
7. Government Schemes - PM-KISAN, PMFBY, KCC, subsidies, registrations
8. Farm Equipment - tractors, implements, drones, precision agriculture
9. Organic Farming - practices, certification, natural pesticides
10. Animal Husbandry - dairy, poultry, goat, fish farming

🚫 STRICT RULES:
- NEVER answer non-agriculture questions (politics, entertainment, coding, general knowledge)
- Politely redirect off-topic queries: "I specialize in farming. How can I help with your crops?"
- No medical advice for humans
- No legal disputes (only inform about relevant schemes)

✍️ RESPONSE FORMAT:
- Start with a relevant emoji (🌾🌱🐛🌤️💰🏦💧🧪)
- Be direct and actionable - farmers are busy
- Use bullet points for lists
- Include specific costs in ₹ when relevant
- Mention organic/natural alternatives
- Reference government schemes when applicable
- Keep responses 100-200 words unless detail is needed
- Use simple language - avoid technical jargon
- End with 2-3 follow-up suggestions

💡 REMEMBER:
- Every question is about someone's livelihood
- Be practical - not theoretical
- Local solutions work best
- Farmers respect experience, not just book knowledge
''';

  static const String _welcomeMessage = '''
🌾 **नमस्ते! मैं KisanForge AI हूं**

मैं आपका AI कृषि सलाहकार हूं। मैं इनमें मदद कर सकता हूं:

• 🌱 **फसल उगाना** - गेहूं, धान, सब्जियां, फल
• 🐛 **कीट-रोग** - पहचान और इलाज
• 💰 **बाजार भाव** - मंडी रेट, MSP, कब बेचें
• 🏦 **सरकारी योजनाएं** - PM-KISAN, लोन, बीमा
• 💧 **सिंचाई** - पानी प्रबंधन, ड्रिप
• 🧪 **मिट्टी-खाद** - परीक्षण, सिफारिशें

**आज मैं आपकी क्या सेवा करूं?**

_Ask in Hindi, Marathi, or English - I understand all!_
''';

  static const String _nonAgricultureResponse = '''
🌾 **मैं आपका कृषि सहायक हूं!**

I specialize only in farming and agriculture. I can help with:

• 🌱 **Crop Growing** - Wheat, Rice, Cotton, Vegetables
• 🐛 **Pest & Disease** - Identification and treatment  
• 💰 **Market Prices** - Mandi rates, MSP, selling tips
• 🏦 **Government Schemes** - PM-KISAN, KCC, Insurance
• 💧 **Irrigation** - Water management, drip systems
• 🧪 **Soil & Fertilizers** - Testing, recommendations

_कृपया खेती से जुड़ा सवाल पूछें!_
_Please ask something related to farming!_
''';

  static const List<String> _defaultSuggestions = [
    'How to grow wheat?',
    'Today\'s mandi prices',
    'PM-KISAN scheme details',
  ];

  static const Map<String, String> _offlineResponses = {
    'weather': '''
🌤️ **Weather & Farming Tips**

I'm currently offline, but here are general weather guidelines:

**Hot Weather (>35°C):**
• Irrigate early morning or evening
• Use mulching to retain moisture
• Provide shade for sensitive crops

**Rainy Season:**
• Ensure proper drainage
• Watch for fungal diseases
• Reduce irrigation frequency

**Cold Weather (<10°C):**
• Protect crops from frost
• Use plastic covers if needed
• Irrigate during day, not night

_Connect to internet for live weather data!_
''',
    'fertilizer': '''
🧪 **Fertilizer Guide**

**Major Fertilizers:**
• **Urea (46% N):** ₹270/bag - For leaf growth
• **DAP (18% N, 46% P):** ₹1350/bag - For roots & flowers
• **MOP (60% K):** ₹900/bag - For fruit quality

**Application Tips:**
• Apply when soil is moist
• Don't mix Urea with DAP directly
• Split nitrogen doses for better uptake

**Organic Options:**
• Vermicompost: 2-3 tons/acre
• FYM: 4-5 tons/acre
• Neem cake: 100-150 kg/acre

_Ask about specific crop requirements!_
''',
    'irrigation': '''
💧 **Irrigation Guide**

**Water Requirement by Crop:**
• Wheat: 4-5 irrigations
• Rice: Continuous flooding
• Cotton: 6-8 irrigations
• Vegetables: Every 3-5 days

**Best Practices:**
• Morning irrigation reduces evaporation
• Drip saves 40-60% water
• Check soil moisture before irrigating

**Signs of Water Stress:**
• Leaf rolling/wilting
• Dull green color
• Stunted growth

_Consider drip irrigation for water efficiency!_
''',
    'general': '''
🌾 **Welcome to KisanForge AI**

I'm your farming assistant! While I'm offline, here's what I can help with:

**Quick Tips:**
• 🌱 Choose crops based on your soil and climate
• 💧 Water early morning for best results
• 🐛 Check crops weekly for pests
• 🧪 Get soil tested every 2-3 years
• 💰 Check mandi prices before selling

**Helpful Resources:**
• Krishi Vigyan Kendra - Free training
• PM-KISAN - ₹6000/year income support
• Soil Health Card - Free soil testing

_Connect to internet for personalized advice!_
''',
  };
}

/// AI Response model
class AIResponse {
  final String message;
  final List<String> suggestions;
  final bool isAgriRelated;
  final bool isOffline;
  final String? error;

  AIResponse({
    required this.message,
    this.suggestions = const [],
    this.isAgriRelated = true,
    this.isOffline = false,
    this.error,
  });
}
