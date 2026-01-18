/// KisanForge AI - Application Configuration
/// Centralized configuration for all environments

class AppConfig {
  static const String appName = 'KisanForge AI';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';

  // Environment
  static const bool isProduction = bool.fromEnvironment('dart.vm.product');
  static const String environment = isProduction ? 'production' : 'development';

  // API Endpoints
  static const String baseApiUrl =
      isProduction
          ? 'https://api.kisanforge.in/v1'
          : 'https://dev-api.kisanforge.in/v1';

  static const String authApiUrl = '$baseApiUrl/auth';
  static const String farmApiUrl = '$baseApiUrl/farms';
  static const String cropApiUrl = '$baseApiUrl/crops';
  static const String marketApiUrl = '$baseApiUrl/market';
  static const String financeApiUrl = '$baseApiUrl/finance';
  static const String advisorApiUrl = '$baseApiUrl/advisor';
  static const String aiApiUrl = '$baseApiUrl/ai';

  // Gemini AI Configuration
  // Get API key from environment or use default (for development)
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AIzaSyCwPQK6rwk-PLACEHOLDER-GET-YOUR-OWN-KEY',
  );
  
  /// IMPORTANT: To get your own FREE Gemini API key:
  /// 1. Go to https://aistudio.google.com/app/apikey
  /// 2. Click "Create API Key"
  /// 3. Replace the placeholder above with your key
  /// OR run with: flutter run --dart-define=GEMINI_API_KEY=your_key_here
  
  static const String geminiModel = 'gemini-1.5-flash';
  static const String geminiLiveModel = 'gemini-1.5-pro';

  // Vertex AI Configuration
  static const String vertexProjectId = String.fromEnvironment(
    'VERTEX_PROJECT_ID',
    defaultValue: 'kisanforge-ai',
  );
  static const String vertexLocation = 'asia-south1'; // Mumbai region

  // Firebase Configuration
  static const int firebaseAuthTimeout = 30000;
  static const int firebaseRetryAttempts = 3;

  // Offline Storage Configuration
  static const String hiveBoxFarms = 'farms';
  static const String hiveBoxCrops = 'crops';
  static const String hiveBoxMarket = 'market';
  static const String hiveBoxSync = 'sync_queue';
  static const String hiveBoxUser = 'user';
  static const String hiveBoxSettings = 'settings';

  // Sync Configuration
  static const int syncIntervalMinutes = 15;
  static const int maxOfflineDays = 30;
  static const int maxPendingSyncs = 1000;

  // Cache Configuration
  static const int imageCacheDays = 7;
  static const int dataCacheMinutes = 30;

  // Supported Languages
  static const Map<String, String> supportedLanguages = {
    'hi': 'हिन्दी',
    'mr': 'मराठी',
    'gu': 'ગુજરાતી',
    'pa': 'ਪੰਜਾਬੀ',
    'bn': 'বাংলা',
    'ta': 'தமிழ்',
    'te': 'తెలుగు',
    'kn': 'ಕನ್ನಡ',
    'ml': 'മലയാളം',
    'or': 'ଓଡ଼ିଆ',
    'as': 'অসমীয়া',
    'en': 'English',
  };

  // Default Language for Maharashtra MVP
  static const String defaultLanguage = 'mr';

  // Bluetooth Sensor Configuration
  static const int btScanTimeout = 10;
  static const String btSensorServiceUuid =
      '0000181a-0000-1000-8000-00805f9b34fb';

  // Map Configuration
  static const double defaultLatitude = 19.7515; // Maharashtra center
  static const double defaultLongitude = 75.7139;
  static const int defaultZoom = 10;

  // Feature Flags
  static const bool enableVoiceAssistant = true;
  static const bool enableBluetoothSensors = true;
  static const bool enableMarketplace = true;
  static const bool enableFinanceHub = true;
  static const bool enableOfflineMaps = true;

  // Rate Limits
  static const int maxDailyAiRequests = 100;
  static const int maxPhotoUploadsPerDay = 50;
  static const int maxMarketListings = 20;
}
