/// KisanForge AI - Dependency Injection
/// Riverpod providers for services, repositories, and state management

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../config/app_config.dart';
import '../../data/local/hive_storage.dart';
import '../../data/remote/api_client.dart';
import '../../services/ai/gemini_vision_service.dart';
import '../../services/ai/farm_predictor_service.dart';
import '../../services/ai/voice_assistant_service.dart';
import '../../services/sync/offline_sync_service.dart';
import '../../services/bluetooth/sensor_service.dart';
import '../../services/location/location_service.dart';
import '../../services/notifications/notification_service.dart';

/// ====== CORE SERVICES ======

/// Dio HTTP Client Provider
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseApiUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Add interceptors
  dio.interceptors.addAll([
    LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print('[DIO] $obj'),
    ),
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add auth token if available
        final token = await ref.read(hiveStorageProvider).getAuthToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        // Add device info
        options.headers['X-App-Version'] = AppConfig.appVersion;
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Handle token refresh
          // ref.read(authProvider.notifier).refreshToken();
        }
        return handler.next(error);
      },
    ),
  ]);

  return dio;
});

/// Connectivity Provider
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged.map((result) => [result]);
});

/// Is Online Provider
final isOnlineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.maybeWhen(
    data: (results) =>
        results.isNotEmpty && !results.contains(ConnectivityResult.none),
    orElse: () => true,
  );
});

/// ====== STORAGE PROVIDERS ======

/// Hive Storage Provider
final hiveStorageProvider = Provider<HiveStorage>((ref) {
  return HiveStorage();
});

/// ====== API CLIENT PROVIDERS ======

/// API Client Provider
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

/// ====== AI SERVICE PROVIDERS ======

/// Gemini Vision Service Provider
final geminiVisionProvider = Provider<GeminiVisionService>((ref) {
  return GeminiVisionService();
});

/// Farm Predictor Service Provider
final farmPredictorProvider = Provider<FarmPredictorService>((ref) {
  return FarmPredictorService(ref.watch(apiClientProvider));
});

/// Voice Assistant Service Provider
final voiceAssistantProvider = Provider<VoiceAssistantService>((ref) {
  return VoiceAssistantService();
});

/// ====== DEVICE SERVICE PROVIDERS ======

/// Sensor Service Provider (Bluetooth)
final sensorServiceProvider = Provider<SensorService>((ref) {
  return SensorService();
});

/// Location Service Provider
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

/// ====== SYNC PROVIDERS ======

/// Offline Sync Service Provider
final offlineSyncProvider = Provider<OfflineSyncService>((ref) {
  return OfflineSyncService(
    ref.watch(apiClientProvider),
    ref.watch(hiveStorageProvider),
  );
});

/// ====== NOTIFICATION PROVIDERS ======

/// Notification Service Provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// ====== USER STATE PROVIDERS ======

/// Current User ID Provider
final currentUserIdProvider = StateProvider<String?>((ref) => null);

/// Current Farm ID Provider
final currentFarmIdProvider = StateProvider<String?>((ref) => null);

/// Selected Language Provider
final selectedLanguageProvider = StateProvider<String>((ref) {
  return AppConfig.defaultLanguage;
});

/// Theme Mode Provider
final themeModeProvider = StateProvider<bool>((ref) => false); // false = light

/// ====== FEATURE FLAG PROVIDERS ======

/// Voice Assistant Enabled Provider
final voiceEnabledProvider = Provider<bool>((ref) {
  return AppConfig.enableVoiceAssistant;
});

/// Bluetooth Sensors Enabled Provider
final bluetoothEnabledProvider = Provider<bool>((ref) {
  return AppConfig.enableBluetoothSensors;
});

/// Marketplace Enabled Provider
final marketplaceEnabledProvider = Provider<bool>((ref) {
  return AppConfig.enableMarketplace;
});

/// Finance Hub Enabled Provider
final financeEnabledProvider = Provider<bool>((ref) {
  return AppConfig.enableFinanceHub;
});
