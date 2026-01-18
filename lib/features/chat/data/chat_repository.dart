/// KisanForge AI - Chat Repository
/// Handles chat persistence and offline support

import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:convert';

/// Chat message model for persistence
class ChatMessageModel {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String> suggestions;
  final String? imageUrl;
  final MessageStatus status;
  final bool isBookmarked;

  ChatMessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.suggestions = const [],
    this.imageUrl,
    this.status = MessageStatus.sent,
    this.isBookmarked = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'isUser': isUser,
    'timestamp': timestamp.toIso8601String(),
    'suggestions': suggestions,
    'imageUrl': imageUrl,
    'status': status.name,
    'isBookmarked': isBookmarked,
  };

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      text: json['text'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
      suggestions: List<String>.from(json['suggestions'] ?? []),
      imageUrl: json['imageUrl'] as String?,
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      isBookmarked: json['isBookmarked'] as bool? ?? false,
    );
  }

  ChatMessageModel copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    List<String>? suggestions,
    String? imageUrl,
    MessageStatus? status,
    bool? isBookmarked,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      suggestions: suggestions ?? this.suggestions,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

enum MessageStatus { sending, sent, error, offline }

/// Chat session model
class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChatMessageModel> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'messages': messages.map((m) => m.toJson()).toList(),
  };

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      messages: (json['messages'] as List)
          .map((m) => ChatMessageModel.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Chat Repository for offline-first chat persistence
class ChatRepository {
  static const String _boxName = 'chat_sessions';
  static const String _offlineQueueBox = 'chat_offline_queue';

  Box<String>? _box;
  Box<String>? _offlineBox;

  /// Initialize the repository
  Future<void> initialize() async {
    _box = await Hive.openBox<String>(_boxName);
    _offlineBox = await Hive.openBox<String>(_offlineQueueBox);
  }

  /// Check if online
  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  /// Save a chat session
  Future<void> saveSession(ChatSession session) async {
    await _box?.put(session.id, jsonEncode(session.toJson()));
  }

  /// Get a chat session
  Future<ChatSession?> getSession(String id) async {
    final data = _box?.get(id);
    if (data == null) return null;
    return ChatSession.fromJson(jsonDecode(data));
  }

  /// Get all chat sessions
  Future<List<ChatSession>> getAllSessions() async {
    final sessions = <ChatSession>[];
    for (final key in _box?.keys ?? []) {
      final data = _box?.get(key);
      if (data != null) {
        sessions.add(ChatSession.fromJson(jsonDecode(data)));
      }
    }
    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sessions;
  }

  /// Delete a chat session
  Future<void> deleteSession(String id) async {
    await _box?.delete(id);
  }

  /// Add message to offline queue
  Future<void> addToOfflineQueue(ChatMessageModel message) async {
    await _offlineBox?.put(message.id, jsonEncode(message.toJson()));
  }

  /// Get offline queue
  Future<List<ChatMessageModel>> getOfflineQueue() async {
    final messages = <ChatMessageModel>[];
    for (final key in _offlineBox?.keys ?? []) {
      final data = _offlineBox?.get(key);
      if (data != null) {
        messages.add(ChatMessageModel.fromJson(jsonDecode(data)));
      }
    }
    return messages;
  }

  /// Clear offline queue
  Future<void> clearOfflineQueue() async {
    await _offlineBox?.clear();
  }

  /// Get bookmarked messages
  Future<List<ChatMessageModel>> getBookmarkedMessages() async {
    final bookmarked = <ChatMessageModel>[];
    for (final session in await getAllSessions()) {
      bookmarked.addAll(session.messages.where((m) => m.isBookmarked));
    }
    return bookmarked;
  }

  /// Offline fallback responses for common queries
  static const Map<String, String> offlineResponses = {
    'weather':
        '🌤️ **Offline Weather Tips:**\n\n'
        '• Check local signs - red sky at night indicates good weather\n'
        '• Monitor cloud patterns for rain prediction\n'
        '• Use traditional methods: ant behavior, leaf curl\n'
        '• Best irrigation time: Early morning (5-7 AM)\n\n'
        '_Connect to internet for live weather data_',
    'disease':
        '🦠 **Offline Disease Guide:**\n\n'
        '**Yellow Leaves:** Usually nitrogen deficiency or overwatering\n'
        '**Brown Spots:** Fungal infection - remove affected leaves\n'
        '**Wilting:** Check water levels and root health\n'
        '**Curled Leaves:** Pest attack or heat stress\n\n'
        '_Take a photo and scan when online for AI diagnosis_',
    'fertilizer':
        '🧪 **Offline Fertilizer Guide:**\n\n'
        '**NPK Ratio Guide:**\n'
        '• Leafy crops: High N (Nitrogen)\n'
        '• Fruiting: Balanced NPK\n'
        '• Root crops: High P & K\n\n'
        '**Application Tips:**\n'
        '• Apply early morning or evening\n'
        '• Water after application\n'
        '• Don\'t apply on wet leaves',
    'irrigation':
        '💧 **Offline Irrigation Guide:**\n\n'
        '**Soil Moisture Test:**\n'
        '1. Dig 4 inches deep\n'
        '2. Squeeze soil in hand\n'
        '3. If it crumbles: Need water\n'
        '4. If it holds shape: Adequate\n\n'
        '**Best Practices:**\n'
        '• Water deeply, less frequently\n'
        '• Mulch to retain moisture\n'
        '• Early morning is best time',
    'pest':
        '🐛 **Offline Pest Control:**\n\n'
        '**Natural Solutions:**\n'
        '• Neem oil spray (5ml/L)\n'
        '• Garlic-chilli spray\n'
        '• Soap water for soft pests\n'
        '• Ash for slug control\n\n'
        '**Prevention:**\n'
        '• Crop rotation\n'
        '• Companion planting\n'
        '• Regular monitoring',
    'price':
        '💰 **Offline Market Tips:**\n\n'
        '**Getting Best Prices:**\n'
        '• Compare prices at multiple mandis\n'
        '• Check MSP (Minimum Support Price)\n'
        '• Consider direct-to-consumer sales\n'
        '• Join FPO for better bargaining\n\n'
        '_Connect online for live market prices_',
    'loan':
        '🏦 **Offline Loan Guide:**\n\n'
        '**Kisan Credit Card (KCC):**\n'
        '• Interest: 4% (with subsidy)\n'
        '• Documents: Land papers, ID proof\n'
        '• Apply at: Any bank branch\n\n'
        '**PM-KISAN:**\n'
        '• ₹6,000/year direct transfer\n'
        '• Check eligibility at CSC center',
    'default':
        '📱 **You\'re currently offline**\n\n'
        'I can still help with:\n'
        '• Basic farming tips\n'
        '• Disease identification guide\n'
        '• Fertilizer recommendations\n'
        '• Irrigation schedules\n'
        '• Market tips\n\n'
        'For AI-powered analysis, please connect to the internet.\n\n'
        '_Your message has been saved and will be processed when online._',
  };

  /// Get offline response based on query
  String getOfflineResponse(String query) {
    final queryLower = query.toLowerCase();

    for (final entry in offlineResponses.entries) {
      if (queryLower.contains(entry.key)) {
        return entry.value;
      }
    }

    return offlineResponses['default']!;
  }
}
