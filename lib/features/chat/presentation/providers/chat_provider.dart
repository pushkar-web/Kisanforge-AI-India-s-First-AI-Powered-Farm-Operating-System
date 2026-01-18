/// KisanForge AI - Chat Provider
/// State management for AI Chat using Riverpod

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../services/ai/kisan_ai_engine.dart';
import '../../../../services/ai/gemini_vision_service.dart';
import '../../data/chat_repository.dart';

/// Chat state
class ChatState {
  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isOnline;
  final bool isRecording;
  final bool isAIReady;
  final String? error;
  final String? currentSessionId;
  final List<String> smartSuggestions;
  final List<ChatSession> chatSessions;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isOnline = true,
    this.isRecording = false,
    this.isAIReady = false,
    this.error,
    this.currentSessionId,
    this.smartSuggestions = const [],
    this.chatSessions = const [],
  });

  ChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isOnline,
    bool? isRecording,
    bool? isAIReady,
    String? error,
    String? currentSessionId,
    List<String>? smartSuggestions,
    List<ChatSession>? chatSessions,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isOnline: isOnline ?? this.isOnline,
      isRecording: isRecording ?? this.isRecording,
      isAIReady: isAIReady ?? this.isAIReady,
      error: error,
      currentSessionId: currentSessionId ?? this.currentSessionId,
      smartSuggestions: smartSuggestions ?? this.smartSuggestions,
      chatSessions: chatSessions ?? this.chatSessions,
    );
  }
}

/// Chat notifier
class ChatNotifier extends StateNotifier<ChatState> {
  final KisanAIEngine _aiEngine;
  final ChatRepository _repository;
  final GeminiVisionService _visionService;
  final Uuid _uuid = const Uuid();

  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  ChatNotifier(this._aiEngine, this._repository, this._visionService)
      : super(const ChatState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await _repository.initialize();

    // Initialize AI Engine
    final aiReady = await _aiEngine.initialize(AppConfig.geminiApiKey);
    state = state.copyWith(isAIReady: aiReady);
    debugPrint('Chat: AI Engine ready = $aiReady');

    _listenToConnectivity();
    _addWelcomeMessage();
    _updateSmartSuggestions();
    await _loadAllSessions();

    // Create new session
    state = state.copyWith(currentSessionId: _uuid.v4());
  }

  Future<void> _loadAllSessions() async {
    final sessions = await _repository.getAllSessions();
    state = state.copyWith(chatSessions: sessions);
  }

  void _listenToConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      result,
    ) {
      final isOnline = result != ConnectivityResult.none;
      state = state.copyWith(isOnline: isOnline);

      // Process offline queue when back online
      if (isOnline) {
        _processOfflineQueue();
      }
    });
  }

  Future<void> _processOfflineQueue() async {
    final queue = await _repository.getOfflineQueue();
    for (final message in queue) {
      if (message.isUser) {
        await _sendMessageToAI(message.text);
      }
    }
    await _repository.clearOfflineQueue();
  }

  void _addWelcomeMessage() {
    final welcomeMessage = ChatMessageModel(
      id: _uuid.v4(),
      text: '🌾 **Namaste! I\'m your AI Farming Assistant**\n\n'
          'नमस्कार! मी तुमचा AI शेती सल्लागार आहे.\n\n'
          'I can help you with:\n'
          '• 🌱 Crop diseases & treatments\n'
          '• 🌤️ Weather-based farming advice\n'
          '• 💰 Market prices & selling tips\n'
          '• 🧪 Soil health & fertilizers\n'
          '• 🏦 Government schemes & loans\n'
          '• 📸 Scan crops for disease detection\n\n'
          '_Ask me anything or tap a suggestion below!_',
      isUser: false,
      timestamp: DateTime.now(),
      suggestions: [
        'What\'s today\'s weather advice?',
        'My crop has yellow spots',
        'Best time to sell wheat?',
      ],
    );

    state = state.copyWith(messages: [welcomeMessage]);
  }

  void _updateSmartSuggestions() {
    // Context-aware suggestions based on time, season, etc.
    final now = DateTime.now();
    final hour = now.hour;
    final month = now.month;

    final suggestions = <String>[];

    // Time-based suggestions
    if (hour >= 5 && hour < 10) {
      suggestions.add('🌅 Morning irrigation tips');
    } else if (hour >= 10 && hour < 16) {
      suggestions.add('☀️ Heat protection for crops');
    } else if (hour >= 16 && hour < 20) {
      suggestions.add('🌆 Evening farming activities');
    }

    // Season-based suggestions (India)
    if (month >= 6 && month <= 9) {
      // Kharif season
      suggestions.addAll([
        '🌧️ Monsoon crop care',
        '🌾 Rice farming tips',
        '🦠 Fungal disease prevention',
      ]);
    } else if (month >= 10 || month <= 2) {
      // Rabi season
      suggestions.addAll([
        '🌾 Wheat cultivation guide',
        '❄️ Winter crop protection',
        '💧 Winter irrigation schedule',
      ]);
    } else {
      // Zaid/Summer
      suggestions.addAll([
        '☀️ Summer crop options',
        '💧 Water management tips',
        '🥒 Vegetable growing guide',
      ]);
    }

    suggestions.addAll([
      '📸 Scan my crop for disease',
      '💰 Today\'s market prices',
      '🏦 Loan & scheme info',
    ]);

    state = state.copyWith(smartSuggestions: suggestions.take(6).toList());
  }

  /// Send a text message
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessageModel(
      id: _uuid.v4(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      status: state.isOnline ? MessageStatus.sending : MessageStatus.offline,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
    );

    if (!state.isOnline) {
      // Save to offline queue
      await _repository.addToOfflineQueue(userMessage);

      // Show offline response
      final offlineResponse = ChatMessageModel(
        id: _uuid.v4(),
        text: _repository.getOfflineResponse(text),
        isUser: false,
        timestamp: DateTime.now(),
        status: MessageStatus.offline,
      );

      state = state.copyWith(
        messages: [...state.messages, offlineResponse],
        isLoading: false,
      );
      return;
    }

    await _sendMessageToAI(text);
  }

  Future<void> _sendMessageToAI(String text) async {
    try {
      // Use new KisanAIEngine
      final response = await _aiEngine.chat(text);

      final aiMessage = ChatMessageModel(
        id: _uuid.v4(),
        text: response.message,
        isUser: false,
        timestamp: DateTime.now(),
        suggestions: response.suggestions,
        status: response.isOffline ? MessageStatus.offline : MessageStatus.sent,
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );

      // Save session
      await _saveCurrentSession();
    } catch (e) {
      debugPrint('Chat: AI Error - $e');

      // Use offline response as fallback
      final fallbackResponse = await _aiEngine.chat(text);

      final aiMessage = ChatMessageModel(
        id: _uuid.v4(),
        text: fallbackResponse.message,
        isUser: false,
        timestamp: DateTime.now(),
        suggestions: fallbackResponse.suggestions,
        status: MessageStatus.offline,
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    }
  }

  /// Send an image for analysis
  Future<void> sendImage(File imageFile, String cropName) async {
    final userMessage = ChatMessageModel(
      id: _uuid.v4(),
      text: '📸 Analyzing image of $cropName...',
      isUser: true,
      timestamp: DateTime.now(),
      imageUrl: imageFile.path,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    if (!state.isOnline) {
      final offlineResponse = ChatMessageModel(
        id: _uuid.v4(),
        text: '📱 **Image saved for analysis**\n\n'
            'You\'re currently offline. The image has been saved and will be '
            'analyzed when you\'re back online.\n\n'
            '_In the meantime, check our offline disease guide for common symptoms._',
        isUser: false,
        timestamp: DateTime.now(),
        status: MessageStatus.offline,
        suggestions: ['Show disease guide', 'Common crop problems'],
      );

      state = state.copyWith(
        messages: [...state.messages, offlineResponse],
        isLoading: false,
      );
      return;
    }

    try {
      final response = await _visionService.analyzeCropImage(
        imageFile: imageFile,
        cropName: cropName,
      );

      String responseText;
      if (response.success && response.result != null) {
        final result = response.result!;
        responseText = '🔬 **Crop Analysis Results**\n\n'
            '**Detected Issue:** ${result.diseaseName}\n'
            '**Confidence:** ${(result.confidence * 100).toStringAsFixed(0)}%\n'
            '**Severity:** ${result.severity}\n\n'
            '**Description:**\n${result.description}\n\n'
            '**Recommended Treatment:**\n';

        if (result.treatments.isNotEmpty) {
          for (final treatment in result.treatments) {
            responseText += '• ${treatment.name}\n';
          }
        }
      } else {
        responseText = '⚠️ **Analysis Error**\n\n'
            '${response.errorMessage ?? "Unable to analyze the image."}\n\n'
            '_Try taking a clearer photo with good lighting._';
      }

      final aiMessage = ChatMessageModel(
        id: _uuid.v4(),
        text: responseText,
        isUser: false,
        timestamp: DateTime.now(),
        suggestions: [
          'Take another photo',
          'Get treatment details',
          'Prevention tips',
        ],
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    } catch (e) {
      final errorMessage = ChatMessageModel(
        id: _uuid.v4(),
        text: '⚠️ **Analysis Failed**\n\n'
            'Unable to analyze the image. Please try again.\n\n'
            'Error: ${e.toString()}',
        isUser: false,
        timestamp: DateTime.now(),
        status: MessageStatus.error,
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isLoading: false,
      );
    }
  }

  /// Analyze image from bytes
  Future<void> sendImageBytes(Uint8List imageBytes, String cropName) async {
    final userMessage = ChatMessageModel(
      id: _uuid.v4(),
      text: '📸 Analyzing image of $cropName...',
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    if (!state.isOnline) {
      final offlineResponse = ChatMessageModel(
        id: _uuid.v4(),
        text: '📱 **Image analysis requires internet**\n\n'
            'Please connect to the internet to analyze crop images.\n\n'
            '_Check our offline disease guide for common symptoms._',
        isUser: false,
        timestamp: DateTime.now(),
        status: MessageStatus.offline,
        suggestions: ['Show disease guide', 'Common crop problems'],
      );

      state = state.copyWith(
        messages: [...state.messages, offlineResponse],
        isLoading: false,
      );
      return;
    }

    try {
      final response = await _visionService.analyzeCropFromBytes(
        imageBytes: imageBytes,
        cropName: cropName,
      );

      String responseText;
      if (response.success && response.result != null) {
        final result = response.result!;
        responseText = '🔬 **Crop Analysis Complete**\n\n'
            '**Detected:** ${result.diseaseName}\n'
            '**Confidence:** ${(result.confidence * 100).toStringAsFixed(0)}%\n'
            '**Severity:** ${result.severity}\n\n'
            '${result.description}';
      } else {
        responseText = '⚠️ Unable to analyze. ${response.errorMessage ?? ""}';
      }

      final aiMessage = ChatMessageModel(
        id: _uuid.v4(),
        text: responseText,
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(
            id: _uuid.v4(),
            text: '⚠️ Analysis failed: ${e.toString()}',
            isUser: false,
            timestamp: DateTime.now(),
            status: MessageStatus.error,
          ),
        ],
        isLoading: false,
      );
    }
  }

  /// Toggle bookmark on a message
  void toggleBookmark(String messageId) {
    final updatedMessages = state.messages.map((m) {
      if (m.id == messageId) {
        return m.copyWith(isBookmarked: !m.isBookmarked);
      }
      return m;
    }).toList();

    state = state.copyWith(messages: updatedMessages);
    _saveCurrentSession();
  }

  /// Clear chat
  void clearChat() {
    state = state.copyWith(messages: [], currentSessionId: _uuid.v4());
    _addWelcomeMessage();
    _updateSmartSuggestions();
  }

  /// Start new chat
  void startNewChat() {
    _saveCurrentSession();
    state = state.copyWith(messages: [], currentSessionId: _uuid.v4());
    _addWelcomeMessage();
    _updateSmartSuggestions();
  }

  /// Load a previous session
  Future<void> loadSession(String sessionId) async {
    final session = await _repository.getSession(sessionId);
    if (session != null) {
      state = state.copyWith(
        messages: session.messages,
        currentSessionId: sessionId,
      );
    }
  }

  /// Get all sessions
  Future<List<ChatSession>> getAllSessions() async {
    return _repository.getAllSessions();
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId) async {
    await _repository.deleteSession(sessionId);
  }

  Future<void> _saveCurrentSession() async {
    if (state.currentSessionId == null) return;
    if (state.messages.isEmpty) return;

    final session = ChatSession(
      id: state.currentSessionId!,
      title: _generateSessionTitle(),
      createdAt: state.messages.first.timestamp,
      updatedAt: DateTime.now(),
      messages: state.messages,
    );

    await _repository.saveSession(session);
  }

  String _generateSessionTitle() {
    // Get first user message as title
    for (final message in state.messages) {
      if (message.isUser) {
        final text = message.text;
        return text.length > 30 ? '${text.substring(0, 30)}...' : text;
      }
    }
    return 'Chat ${DateTime.now().toString().substring(0, 10)}';
  }

  /// Set recording state
  void setRecording(bool isRecording) {
    state = state.copyWith(isRecording: isRecording);
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}

/// Providers
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

final geminiVisionServiceProvider = Provider<GeminiVisionService>((ref) {
  return GeminiVisionService();
});

final kisanAIEngineProvider = Provider<KisanAIEngine>((ref) {
  return KisanAIEngine();
});

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final aiEngine = ref.watch(kisanAIEngineProvider);
  final repository = ref.watch(chatRepositoryProvider);
  final visionService = ref.watch(geminiVisionServiceProvider);
  return ChatNotifier(aiEngine, repository, visionService);
});
