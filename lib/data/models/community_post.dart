/// KisanForge AI - Community Post Model
/// Data model for community forum posts

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'community_post.g.dart';

@HiveType(typeId: 10)
class CommunityPost extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String authorId;

  @HiveField(2)
  final String authorName;

  @HiveField(3)
  final String? authorAvatarUrl;

  @HiveField(4)
  final String title;

  @HiveField(5)
  final String content;

  @HiveField(6)
  final String category;

  @HiveField(7)
  final List<String> tags;

  @HiveField(8)
  final List<String> imageUrls;

  @HiveField(9)
  final int likesCount;

  @HiveField(10)
  final int commentsCount;

  @HiveField(11)
  final bool isLikedByUser;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final DateTime? updatedAt;

  @HiveField(14)
  final String language;

  @HiveField(15)
  final String? location;

  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.title,
    required this.content,
    required this.category,
    this.tags = const [],
    this.imageUrls = const [],
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLikedByUser = false,
    required this.createdAt,
    this.updatedAt,
    this.language = 'en',
    this.location,
  });

  CommunityPost copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? title,
    String? content,
    String? category,
    List<String>? tags,
    List<String>? imageUrls,
    int? likesCount,
    int? commentsCount,
    bool? isLikedByUser,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? language,
    String? location,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      imageUrls: imageUrls ?? this.imageUrls,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      language: language ?? this.language,
      location: location ?? this.location,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'title': title,
      'content': content,
      'category': category,
      'tags': tags,
      'imageUrls': imageUrls,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'isLikedByUser': isLikedByUser,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'language': language,
      'location': location,
    };
  }

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      id: json['id'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      title: json['title'] as String,
      content: json['content'] as String,
      category: json['category'] as String,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      imageUrls: (json['imageUrls'] as List<dynamic>?)?.cast<String>() ?? [],
      likesCount: json['likesCount'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
      isLikedByUser: json['isLikedByUser'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      language: json['language'] as String? ?? 'en',
      location: json['location'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        authorAvatarUrl,
        title,
        content,
        category,
        tags,
        imageUrls,
        likesCount,
        commentsCount,
        isLikedByUser,
        createdAt,
        updatedAt,
        language,
        location,
      ];
}

/// Post categories for community forum
class PostCategory {
  static const String cropCare = 'crop_care';
  static const String pestControl = 'pest_control';
  static const String irrigation = 'irrigation';
  static const String marketing = 'marketing';
  static const String equipment = 'equipment';
  static const String weather = 'weather';
  static const String government = 'government';
  static const String success = 'success_story';
  static const String question = 'question';
  static const String tip = 'farming_tip';

  static const List<String> all = [
    cropCare,
    pestControl,
    irrigation,
    marketing,
    equipment,
    weather,
    government,
    success,
    question,
    tip,
  ];

  static String getDisplayName(String category) {
    switch (category) {
      case cropCare:
        return 'Crop Care';
      case pestControl:
        return 'Pest Control';
      case irrigation:
        return 'Irrigation';
      case marketing:
        return 'Marketing';
      case equipment:
        return 'Equipment';
      case weather:
        return 'Weather';
      case government:
        return 'Govt. Schemes';
      case success:
        return 'Success Story';
      case question:
        return 'Question';
      case tip:
        return 'Farming Tip';
      default:
        return category;
    }
  }

  static String getLocalName(String category) {
    switch (category) {
      case cropCare:
        return 'पीक काळजी';
      case pestControl:
        return 'कीड नियंत्रण';
      case irrigation:
        return 'सिंचन';
      case marketing:
        return 'विपणन';
      case equipment:
        return 'उपकरणे';
      case weather:
        return 'हवामान';
      case government:
        return 'सरकारी योजना';
      case success:
        return 'यशोगाथा';
      case question:
        return 'प्रश्न';
      case tip:
        return 'शेती टिप';
      default:
        return category;
    }
  }
}
