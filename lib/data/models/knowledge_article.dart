/// KisanForge AI - Knowledge Article Model
/// Data model for knowledge base articles and tutorials

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'knowledge_article.g.dart';

@HiveType(typeId: 20)
class KnowledgeArticle extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String titleLocal;

  @HiveField(3)
  final String summary;

  @HiveField(4)
  final String content;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final List<String> tags;

  @HiveField(7)
  final String? thumbnailUrl;

  @HiveField(8)
  final String? videoUrl;

  @HiveField(9)
  final int readTimeMinutes;

  @HiveField(10)
  final String authorName;

  @HiveField(11)
  final bool isBookmarked;

  @HiveField(12)
  final int viewCount;

  @HiveField(13)
  final double rating;

  @HiveField(14)
  final String language;

  @HiveField(15)
  final DateTime publishedAt;

  @HiveField(16)
  final DateTime? updatedAt;

  const KnowledgeArticle({
    required this.id,
    required this.title,
    required this.titleLocal,
    required this.summary,
    required this.content,
    required this.category,
    this.tags = const [],
    this.thumbnailUrl,
    this.videoUrl,
    required this.readTimeMinutes,
    required this.authorName,
    this.isBookmarked = false,
    this.viewCount = 0,
    this.rating = 0.0,
    this.language = 'en',
    required this.publishedAt,
    this.updatedAt,
  });

  KnowledgeArticle copyWith({
    String? id,
    String? title,
    String? titleLocal,
    String? summary,
    String? content,
    String? category,
    List<String>? tags,
    String? thumbnailUrl,
    String? videoUrl,
    int? readTimeMinutes,
    String? authorName,
    bool? isBookmarked,
    int? viewCount,
    double? rating,
    String? language,
    DateTime? publishedAt,
    DateTime? updatedAt,
  }) {
    return KnowledgeArticle(
      id: id ?? this.id,
      title: title ?? this.title,
      titleLocal: titleLocal ?? this.titleLocal,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      readTimeMinutes: readTimeMinutes ?? this.readTimeMinutes,
      authorName: authorName ?? this.authorName,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      viewCount: viewCount ?? this.viewCount,
      rating: rating ?? this.rating,
      language: language ?? this.language,
      publishedAt: publishedAt ?? this.publishedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleLocal': titleLocal,
      'summary': summary,
      'content': content,
      'category': category,
      'tags': tags,
      'thumbnailUrl': thumbnailUrl,
      'videoUrl': videoUrl,
      'readTimeMinutes': readTimeMinutes,
      'authorName': authorName,
      'isBookmarked': isBookmarked,
      'viewCount': viewCount,
      'rating': rating,
      'language': language,
      'publishedAt': publishedAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory KnowledgeArticle.fromJson(Map<String, dynamic> json) {
    return KnowledgeArticle(
      id: json['id'] as String,
      title: json['title'] as String,
      titleLocal: json['titleLocal'] as String? ?? json['title'] as String,
      summary: json['summary'] as String,
      content: json['content'] as String,
      category: json['category'] as String,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      thumbnailUrl: json['thumbnailUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      readTimeMinutes: json['readTimeMinutes'] as int? ?? 5,
      authorName: json['authorName'] as String? ?? 'KisanForge',
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      viewCount: json['viewCount'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      language: json['language'] as String? ?? 'en',
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        titleLocal,
        summary,
        content,
        category,
        tags,
        thumbnailUrl,
        videoUrl,
        readTimeMinutes,
        authorName,
        isBookmarked,
        viewCount,
        rating,
        language,
        publishedAt,
        updatedAt,
      ];
}

/// Knowledge article categories
class KnowledgeCategory {
  static const String cropGuide = 'crop_guide';
  static const String pestManagement = 'pest_management';
  static const String soilHealth = 'soil_health';
  static const String irrigation = 'irrigation';
  static const String organicFarming = 'organic_farming';
  static const String govtSchemes = 'govt_schemes';
  static const String marketTips = 'market_tips';
  static const String equipmentGuide = 'equipment_guide';
  static const String weather = 'weather';
  static const String finance = 'finance';

  static const List<String> all = [
    cropGuide,
    pestManagement,
    soilHealth,
    irrigation,
    organicFarming,
    govtSchemes,
    marketTips,
    equipmentGuide,
    weather,
    finance,
  ];

  static String getDisplayName(String category) {
    switch (category) {
      case cropGuide:
        return 'Crop Guide';
      case pestManagement:
        return 'Pest Management';
      case soilHealth:
        return 'Soil Health';
      case irrigation:
        return 'Irrigation';
      case organicFarming:
        return 'Organic Farming';
      case govtSchemes:
        return 'Govt. Schemes';
      case marketTips:
        return 'Market Tips';
      case equipmentGuide:
        return 'Equipment Guide';
      case weather:
        return 'Weather';
      case finance:
        return 'Finance';
      default:
        return category;
    }
  }

  static String getLocalName(String category) {
    switch (category) {
      case cropGuide:
        return 'पीक मार्गदर्शन';
      case pestManagement:
        return 'कीड व्यवस्थापन';
      case soilHealth:
        return 'माती आरोग्य';
      case irrigation:
        return 'सिंचन';
      case organicFarming:
        return 'सेंद्रिय शेती';
      case govtSchemes:
        return 'सरकारी योजना';
      case marketTips:
        return 'बाजार टिप्स';
      case equipmentGuide:
        return 'उपकरण मार्गदर्शन';
      case weather:
        return 'हवामान';
      case finance:
        return 'वित्त';
      default:
        return category;
    }
  }

  static String getIcon(String category) {
    switch (category) {
      case cropGuide:
        return '🌾';
      case pestManagement:
        return '🐛';
      case soilHealth:
        return '🌍';
      case irrigation:
        return '💧';
      case organicFarming:
        return '🌿';
      case govtSchemes:
        return '🏛️';
      case marketTips:
        return '📈';
      case equipmentGuide:
        return '🚜';
      case weather:
        return '🌤️';
      case finance:
        return '💰';
      default:
        return '📚';
    }
  }
}
