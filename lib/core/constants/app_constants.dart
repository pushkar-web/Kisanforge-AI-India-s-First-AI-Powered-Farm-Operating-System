/// KisanForge AI - Application Constants
/// Centralized constants for the entire application

class AppConstants {
  AppConstants._();

  // Route Names
  static const String routeSplash = 'splash';
  static const String routeOnboarding = 'onboarding';
  static const String routeLogin = 'login';
  static const String routeOtp = 'otp';
  static const String routeHome = 'home';
  static const String routeDashboard = 'dashboard';
  static const String routeCropDoctor = 'crop-doctor';
  static const String routeCropDoctorResult = 'crop-doctor-result';
  static const String routeMarket = 'market';
  static const String routeMarketListing = 'market-listing';
  static const String routeMarketCreate = 'market-create';
  static const String routeAdvisor = 'advisor';
  static const String routeFinance = 'finance';
  static const String routeLoanApplication = 'loan-application';
  static const String routeProfile = 'profile';
  static const String routeFarmDetails = 'farm-details';
  static const String routeAddFarm = 'add-farm';
  static const String routeSettings = 'settings';
  static const String routeNotifications = 'notifications';
  
  // New Feature Routes
  static const String routeCommunity = 'community';
  static const String routeCommunityPost = 'community-post';
  static const String routeCommunityCreate = 'community-create';
  static const String routeWeather = 'weather';
  static const String routeCalendar = 'calendar';
  static const String routeCalendarEvent = 'calendar-event';
  static const String routeKnowledge = 'knowledge';
  static const String routeKnowledgeArticle = 'knowledge-article';
  static const String routeInventory = 'inventory';
  static const String routeInventoryAdd = 'inventory-add';
  static const String routeWater = 'water';
  static const String routeIrrigationPlan = 'irrigation-plan';
  static const String routeAchievements = 'achievements';
  static const String routeLeaderboard = 'leaderboard';

  // Asset Paths
  static const String assetsImages = 'assets/images';
  static const String assetsIcons = 'assets/icons';
  static const String assetsAnimations = 'assets/animations';
  static const String assetsFonts = 'assets/fonts';

  // Image Assets
  static const String logoFull = '$assetsImages/logo_full.png';
  static const String logoIcon = '$assetsImages/logo_icon.png';
  static const String onboarding1 = '$assetsImages/onboarding_1.png';
  static const String onboarding2 = '$assetsImages/onboarding_2.png';
  static const String onboarding3 = '$assetsImages/onboarding_3.png';
  static const String placeholderCrop = '$assetsImages/placeholder_crop.png';
  static const String placeholderFarm = '$assetsImages/placeholder_farm.png';
  static const String noDataIllustration = '$assetsImages/no_data.png';
  static const String successIllustration = '$assetsImages/success.png';
  static const String errorIllustration = '$assetsImages/error.png';

  // Animation Assets
  static const String loadingAnimation = '$assetsAnimations/loading.json';
  static const String successAnimation = '$assetsAnimations/success.json';
  static const String scanningAnimation = '$assetsAnimations/scanning.json';
  static const String voiceAnimation = '$assetsAnimations/voice_wave.json';
  static const String weatherAnimation = '$assetsAnimations/weather.json';

  // Icon Assets
  static const String iconDashboard = '$assetsIcons/dashboard.svg';
  static const String iconCropDoctor = '$assetsIcons/crop_doctor.svg';
  static const String iconMarket = '$assetsIcons/market.svg';
  static const String iconAdvisor = '$assetsIcons/advisor.svg';
  static const String iconFinance = '$assetsIcons/finance.svg';
  static const String iconVoice = '$assetsIcons/voice.svg';
  static const String iconCamera = '$assetsIcons/camera.svg';
  static const String iconWeather = '$assetsIcons/weather.svg';
  static const String iconSoil = '$assetsIcons/soil.svg';
  static const String iconWater = '$assetsIcons/water.svg';

  // Crop Categories
  static const List<String> cropCategories = [
    'cereals',
    'pulses',
    'oilseeds',
    'vegetables',
    'fruits',
    'cotton',
    'sugarcane',
    'spices',
    'flowers',
    'other',
  ];

  // Maharashtra Crops (MVP Focus)
  static const List<String> maharashtraCrops = [
    'cotton',
    'soybean',
    'sugarcane',
    'jowar',
    'bajra',
    'wheat',
    'rice',
    'onion',
    'grapes',
    'pomegranate',
    'orange',
    'banana',
    'turmeric',
    'ginger',
    'chilli',
  ];

  // Disease Categories
  static const List<String> diseaseCategories = [
    'fungal',
    'bacterial',
    'viral',
    'pest',
    'nutrient_deficiency',
    'water_stress',
    'unknown',
  ];

  // Severity Levels
  static const List<String> severityLevels = [
    'none',
    'low',
    'medium',
    'high',
    'critical',
  ];

  // Market Listing Status
  static const List<String> listingStatus = [
    'draft',
    'active',
    'pending',
    'sold',
    'expired',
    'cancelled',
  ];

  // Loan Types
  static const List<String> loanTypes = [
    'crop_loan',
    'kcc',
    'equipment_loan',
    'land_development',
    'irrigation',
    'warehouse',
    'solar_pump',
  ];

  // Weather Conditions
  static const List<String> weatherConditions = [
    'sunny',
    'cloudy',
    'rainy',
    'stormy',
    'foggy',
    'windy',
    'humid',
    'dry',
  ];

  // Soil Types
  static const List<String> soilTypes = [
    'black_cotton',
    'red',
    'alluvial',
    'laterite',
    'sandy',
    'clayey',
    'loamy',
    'saline',
  ];

  // Irrigation Types
  static const List<String> irrigationTypes = [
    'drip',
    'sprinkler',
    'flood',
    'furrow',
    'canal',
    'well',
    'borewell',
    'rainfed',
  ];

  // Units
  static const String unitArea = 'acre';
  static const String unitWeight = 'quintal';
  static const String unitCurrency = '₹';
  static const String unitTemperature = '°C';
  static const String unitRainfall = 'mm';
  static const String unitHumidity = '%';

  // Date Formats
  static const String dateFormatFull = 'dd MMMM yyyy';
  static const String dateFormatShort = 'dd/MM/yyyy';
  static const String dateFormatMonth = 'MMM yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image Limits
  static const int maxImageSizeMb = 5;
  static const int maxImageWidth = 1920;
  static const int maxImageHeight = 1080;
  static const int thumbnailSize = 150;

  // Timeouts (in seconds)
  static const int apiTimeoutSeconds = 30;
  static const int uploadTimeoutSeconds = 60;
  static const int aiTimeoutSeconds = 45;

  // Voice Recognition
  static const int voiceListenDurationSeconds = 10;
  static const double voiceMinConfidence = 0.7;
}

/// Crop disease severity color mapping
class SeverityColors {
  static const Map<String, int> colors = {
    'none': 0xFF4CAF50,
    'low': 0xFF8BC34A,
    'medium': 0xFFFFEB3B,
    'high': 0xFFFF9800,
    'critical': 0xFFF44336,
  };
}

/// Hive Type IDs for adapters
class HiveTypeIds {
  static const int user = 0;
  static const int farm = 1;
  static const int cropHealth = 2;
  static const int marketListing = 3;
  static const int transaction = 4;
  static const int weatherData = 5;
  static const int soilData = 6;
  static const int advisorAlert = 7;
  static const int loanApplication = 8;
  static const int syncItem = 9;
  static const int geoLocation = 10;
}
