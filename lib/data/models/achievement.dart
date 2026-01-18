/// KisanForge AI - Achievement Model
/// Data model for gamification and farmer achievements

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'achievement.g.dart';

@HiveType(typeId: 28)
class Achievement extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String titleLocal;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final String descriptionLocal;

  @HiveField(5)
  final String icon;

  @HiveField(6)
  final AchievementCategory category;

  @HiveField(7)
  final AchievementTier tier;

  @HiveField(8)
  final int pointsValue;

  @HiveField(9)
  final int targetValue;

  @HiveField(10)
  final int currentProgress;

  @HiveField(11)
  final bool isUnlocked;

  @HiveField(12)
  final DateTime? unlockedAt;

  @HiveField(13)
  final bool isHidden;

  const Achievement({
    required this.id,
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
    required this.icon,
    required this.category,
    required this.tier,
    required this.pointsValue,
    required this.targetValue,
    this.currentProgress = 0,
    this.isUnlocked = false,
    this.unlockedAt,
    this.isHidden = false,
  });

  double get progressPercentage =>
      targetValue > 0 ? (currentProgress / targetValue).clamp(0, 1) : 0;

  bool get isComplete => currentProgress >= targetValue;

  Achievement copyWith({
    String? id,
    String? title,
    String? titleLocal,
    String? description,
    String? descriptionLocal,
    String? icon,
    AchievementCategory? category,
    AchievementTier? tier,
    int? pointsValue,
    int? targetValue,
    int? currentProgress,
    bool? isUnlocked,
    DateTime? unlockedAt,
    bool? isHidden,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      titleLocal: titleLocal ?? this.titleLocal,
      description: description ?? this.description,
      descriptionLocal: descriptionLocal ?? this.descriptionLocal,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      tier: tier ?? this.tier,
      pointsValue: pointsValue ?? this.pointsValue,
      targetValue: targetValue ?? this.targetValue,
      currentProgress: currentProgress ?? this.currentProgress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      isHidden: isHidden ?? this.isHidden,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleLocal': titleLocal,
      'description': description,
      'descriptionLocal': descriptionLocal,
      'icon': icon,
      'category': category.index,
      'tier': tier.index,
      'pointsValue': pointsValue,
      'targetValue': targetValue,
      'currentProgress': currentProgress,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'isHidden': isHidden,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      titleLocal: json['titleLocal'] as String? ?? json['title'] as String,
      description: json['description'] as String,
      descriptionLocal: json['descriptionLocal'] as String? ??
          json['description'] as String,
      icon: json['icon'] as String,
      category: AchievementCategory.values[json['category'] as int],
      tier: AchievementTier.values[json['tier'] as int],
      pointsValue: json['pointsValue'] as int,
      targetValue: json['targetValue'] as int,
      currentProgress: json['currentProgress'] as int? ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
      isHidden: json['isHidden'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        titleLocal,
        description,
        descriptionLocal,
        icon,
        category,
        tier,
        pointsValue,
        targetValue,
        currentProgress,
        isUnlocked,
        unlockedAt,
        isHidden,
      ];
}

@HiveType(typeId: 29)
enum AchievementCategory {
  @HiveField(0)
  cropDoctor,
  @HiveField(1)
  market,
  @HiveField(2)
  community,
  @HiveField(3)
  learning,
  @HiveField(4)
  sustainability,
  @HiveField(5)
  consistency,
  @HiveField(6)
  innovation,
  @HiveField(7)
  special,
}

@HiveType(typeId: 30)
enum AchievementTier {
  @HiveField(0)
  bronze,
  @HiveField(1)
  silver,
  @HiveField(2)
  gold,
  @HiveField(3)
  platinum,
  @HiveField(4)
  diamond,
}

extension AchievementCategoryExtension on AchievementCategory {
  String get displayName {
    switch (this) {
      case AchievementCategory.cropDoctor:
        return 'Crop Doctor';
      case AchievementCategory.market:
        return 'Market Master';
      case AchievementCategory.community:
        return 'Community Leader';
      case AchievementCategory.learning:
        return 'Knowledge Seeker';
      case AchievementCategory.sustainability:
        return 'Eco Warrior';
      case AchievementCategory.consistency:
        return 'Dedicated Farmer';
      case AchievementCategory.innovation:
        return 'Innovator';
      case AchievementCategory.special:
        return 'Special';
    }
  }

  String get localName {
    switch (this) {
      case AchievementCategory.cropDoctor:
        return 'पीक डॉक्टर';
      case AchievementCategory.market:
        return 'बाजार तज्ञ';
      case AchievementCategory.community:
        return 'समुदाय नेता';
      case AchievementCategory.learning:
        return 'ज्ञान अन्वेषक';
      case AchievementCategory.sustainability:
        return 'पर्यावरण योद्धा';
      case AchievementCategory.consistency:
        return 'समर्पित शेतकरी';
      case AchievementCategory.innovation:
        return 'नवोन्मेषक';
      case AchievementCategory.special:
        return 'विशेष';
    }
  }

  String get icon {
    switch (this) {
      case AchievementCategory.cropDoctor:
        return '🩺';
      case AchievementCategory.market:
        return '📈';
      case AchievementCategory.community:
        return '👥';
      case AchievementCategory.learning:
        return '📚';
      case AchievementCategory.sustainability:
        return '🌍';
      case AchievementCategory.consistency:
        return '🎯';
      case AchievementCategory.innovation:
        return '💡';
      case AchievementCategory.special:
        return '⭐';
    }
  }
}

extension AchievementTierExtension on AchievementTier {
  String get displayName {
    switch (this) {
      case AchievementTier.bronze:
        return 'Bronze';
      case AchievementTier.silver:
        return 'Silver';
      case AchievementTier.gold:
        return 'Gold';
      case AchievementTier.platinum:
        return 'Platinum';
      case AchievementTier.diamond:
        return 'Diamond';
    }
  }

  String get localName {
    switch (this) {
      case AchievementTier.bronze:
        return 'कांस्य';
      case AchievementTier.silver:
        return 'चांदी';
      case AchievementTier.gold:
        return 'सोने';
      case AchievementTier.platinum:
        return 'प्लॅटिनम';
      case AchievementTier.diamond:
        return 'हिरा';
    }
  }

  int get multiplier {
    switch (this) {
      case AchievementTier.bronze:
        return 1;
      case AchievementTier.silver:
        return 2;
      case AchievementTier.gold:
        return 3;
      case AchievementTier.platinum:
        return 5;
      case AchievementTier.diamond:
        return 10;
    }
  }
}

/// Farmer level and progress tracking
@HiveType(typeId: 31)
class FarmerLevel extends Equatable {
  @HiveField(0)
  final int level;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String titleLocal;

  @HiveField(3)
  final int currentXP;

  @HiveField(4)
  final int xpToNextLevel;

  @HiveField(5)
  final int totalAchievements;

  @HiveField(6)
  final int unlockedAchievements;

  const FarmerLevel({
    required this.level,
    required this.title,
    required this.titleLocal,
    required this.currentXP,
    required this.xpToNextLevel,
    required this.totalAchievements,
    required this.unlockedAchievements,
  });

  double get progressToNextLevel =>
      xpToNextLevel > 0 ? (currentXP / xpToNextLevel).clamp(0, 1) : 0;

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'title': title,
      'titleLocal': titleLocal,
      'currentXP': currentXP,
      'xpToNextLevel': xpToNextLevel,
      'totalAchievements': totalAchievements,
      'unlockedAchievements': unlockedAchievements,
    };
  }

  factory FarmerLevel.fromJson(Map<String, dynamic> json) {
    return FarmerLevel(
      level: json['level'] as int,
      title: json['title'] as String,
      titleLocal: json['titleLocal'] as String? ?? json['title'] as String,
      currentXP: json['currentXP'] as int,
      xpToNextLevel: json['xpToNextLevel'] as int,
      totalAchievements: json['totalAchievements'] as int,
      unlockedAchievements: json['unlockedAchievements'] as int,
    );
  }

  @override
  List<Object?> get props => [
        level,
        title,
        titleLocal,
        currentXP,
        xpToNextLevel,
        totalAchievements,
        unlockedAchievements,
      ];
}

/// Predefined farmer titles based on level
class FarmerTitles {
  static String getTitleForLevel(int level) {
    if (level <= 5) return 'Beginner Farmer';
    if (level <= 10) return 'Junior Farmer';
    if (level <= 20) return 'Experienced Farmer';
    if (level <= 35) return 'Expert Farmer';
    if (level <= 50) return 'Master Farmer';
    if (level <= 75) return 'Farming Guru';
    return 'Farming Legend';
  }

  static String getLocalTitleForLevel(int level) {
    if (level <= 5) return 'नवीन शेतकरी';
    if (level <= 10) return 'कनिष्ठ शेतकरी';
    if (level <= 20) return 'अनुभवी शेतकरी';
    if (level <= 35) return 'तज्ञ शेतकरी';
    if (level <= 50) return 'मास्टर शेतकरी';
    if (level <= 75) return 'शेती गुरू';
    return 'शेती दंतकथा';
  }
}
