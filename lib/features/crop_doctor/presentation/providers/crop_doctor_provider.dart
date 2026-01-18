/// KisanForge AI - Crop Doctor Provider
/// State management for crop disease detection

import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../data/models/crop_health.dart';
import '../../../../core/di/injection.dart';

/// Crop Doctor state
class CropDoctorState {
  final bool isAnalyzing;
  final String? error;
  final String? currentImagePath;
  final String? currentCropName;
  final CropHealth? currentDiagnosis;
  final String? lastDiagnosisId;
  final List<CropHealth> diagnosisHistory;

  const CropDoctorState({
    this.isAnalyzing = false,
    this.error,
    this.currentImagePath,
    this.currentCropName,
    this.currentDiagnosis,
    this.lastDiagnosisId,
    this.diagnosisHistory = const [],
  });

  CropDoctorState copyWith({
    bool? isAnalyzing,
    String? error,
    String? currentImagePath,
    String? currentCropName,
    CropHealth? currentDiagnosis,
    String? lastDiagnosisId,
    List<CropHealth>? diagnosisHistory,
  }) {
    return CropDoctorState(
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      error: error,
      currentImagePath: currentImagePath ?? this.currentImagePath,
      currentCropName: currentCropName ?? this.currentCropName,
      currentDiagnosis: currentDiagnosis ?? this.currentDiagnosis,
      lastDiagnosisId: lastDiagnosisId ?? this.lastDiagnosisId,
      diagnosisHistory: diagnosisHistory ?? this.diagnosisHistory,
    );
  }
}

/// Crop Doctor notifier
class CropDoctorNotifier extends StateNotifier<CropDoctorState> {
  final Ref _ref;
  final Uuid _uuid = const Uuid();

  CropDoctorNotifier(this._ref) : super(const CropDoctorState());

  /// Analyze image for crop disease
  Future<void> analyzeImage({
    required File imageFile,
    required String cropName,
  }) async {
    state = state.copyWith(
      isAnalyzing: true,
      error: null,
      currentImagePath: imageFile.path,
      currentCropName: cropName,
    );

    try {
      final geminiService = _ref.read(geminiVisionProvider);

      // Analyze with Gemini Vision
      final response = await geminiService.analyzeCropImage(
        imageFile: imageFile,
        cropName: cropName,
        language: 'mr', // Maharashtra default
      );

      if (!response.success || response.result == null) {
        throw Exception(response.errorMessage ?? 'Analysis failed');
      }

      // Create CropHealth record
      final diagnosisId = _uuid.v4();
      final now = DateTime.now();

      final cropHealth = CropHealth(
        id: diagnosisId,
        farmId: 'default_farm', // TODO: Get from selected farm
        userId: 'current_user', // TODO: Get from auth
        cropName: cropName,
        imageLocalPath: imageFile.path,
        diagnosis: response.result,
        status: 'completed',
        capturedAt: now,
        analyzedAt: now,
        createdAt: now,
        updatedAt: now,
        isSynced: false,
      );

      // Save to local storage
      final hiveStorage = _ref.read(hiveStorageProvider);
      await hiveStorage.saveCropHealth(cropHealth);

      // Update state
      state = state.copyWith(
        isAnalyzing: false,
        currentDiagnosis: cropHealth,
        lastDiagnosisId: diagnosisId,
        diagnosisHistory: [cropHealth, ...state.diagnosisHistory],
      );
    } catch (e) {
      state = state.copyWith(isAnalyzing: false, error: e.toString());
    }
  }

  /// Load diagnosis history
  Future<void> loadDiagnosisHistory() async {
    try {
      final hiveStorage = _ref.read(hiveStorageProvider);
      final history = await hiveStorage.getRecentCropHealth(limit: 20);

      state = state.copyWith(diagnosisHistory: history);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Load specific diagnosis
  Future<void> loadDiagnosis(String diagnosisId) async {
    try {
      // Find in history first
      final existing =
          state.diagnosisHistory.where((d) => d.id == diagnosisId).firstOrNull;
      if (existing != null) {
        state = state.copyWith(currentDiagnosis: existing);
        return;
      }

      // Load from storage
      final hiveStorage = _ref.read(hiveStorageProvider);
      final cropHealthBox = await hiveStorage.cropHealthBox;
      final diagnosis = cropHealthBox.get(diagnosisId);

      if (diagnosis != null) {
        state = state.copyWith(currentDiagnosis: diagnosis);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Cancel ongoing analysis
  void cancelAnalysis() {
    state = state.copyWith(
      isAnalyzing: false,
      currentImagePath: null,
      currentCropName: null,
    );
  }

  /// Clear current diagnosis
  void clearCurrentDiagnosis() {
    state = state.copyWith(currentDiagnosis: null, lastDiagnosisId: null);
  }
}

/// Crop Doctor provider
final cropDoctorProvider =
    StateNotifierProvider<CropDoctorNotifier, CropDoctorState>((ref) {
  return CropDoctorNotifier(ref);
});
