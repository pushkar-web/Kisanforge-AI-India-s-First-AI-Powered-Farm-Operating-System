/// KisanForge AI - Exports
/// Barrel file for easy imports

// Core
export 'core/config/app_config.dart';
export 'core/theme/app_theme.dart';
export 'core/constants/app_constants.dart';
export 'core/router/app_router.dart';
export 'core/di/injection.dart';

// Data Models
export 'data/models/user.dart';
export 'data/models/farm.dart';
export 'data/models/crop_health.dart';
export 'data/models/market_listing.dart';
export 'data/models/advisor_alert.dart';
export 'data/models/loan_application.dart';
export 'data/models/sync_item.dart';
export 'data/models/geo_location.dart';

// Data Layer
export 'data/local/hive_storage.dart';
export 'data/remote/api_client.dart';

// Services
export 'services/ai/gemini_vision_service.dart';
export 'services/ai/farm_predictor_service.dart';
export 'services/ai/voice_assistant_service.dart';
export 'services/bluetooth/bluetooth_soil_service.dart';
export 'services/sync/sync_manager.dart';

// Shared Widgets
export 'shared/widgets/voice_fab.dart';
export 'shared/widgets/kisan_card.dart';
export 'shared/widgets/app_shell.dart';
export 'shared/widgets/cyber_stat_card.dart';
export 'shared/widgets/animated_cyber_background.dart';
export 'shared/widgets/futuristic_bottom_nav.dart';
export 'shared/widgets/holographic_card.dart';
export 'shared/widgets/enhanced_dashboard_widgets.dart';
export 'shared/widgets/animated_counter.dart';

// Feature Screens
export 'features/dashboard/presentation/screens/dashboard_screen.dart';
export 'features/dashboard/presentation/providers/dashboard_provider.dart';

export 'features/crop_doctor/presentation/screens/crop_doctor_screen.dart';
export 'features/crop_doctor/presentation/screens/diagnosis_result_screen.dart';
export 'features/crop_doctor/presentation/providers/crop_doctor_provider.dart';

export 'features/market/presentation/screens/market_screen.dart';
export 'features/market/presentation/providers/market_provider.dart'
    hide PricePrediction;
export 'features/market/presentation/widgets/market_listing_card.dart';

export 'features/advisor/presentation/screens/advisor_screen.dart';
export 'features/advisor/presentation/providers/advisor_provider.dart';

export 'features/finance/presentation/screens/finance_screen.dart';
export 'features/finance/presentation/providers/finance_provider.dart';

// New Feature Screens
export 'features/notifications/presentation/screens/notifications_screen.dart';
export 'features/profile/presentation/screens/profile_screen.dart';
export 'features/onboarding/presentation/screens/onboarding_screen.dart';
