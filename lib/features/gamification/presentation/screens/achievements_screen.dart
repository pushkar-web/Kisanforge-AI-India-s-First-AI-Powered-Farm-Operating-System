/// KisanForge AI - Achievements Screen
/// Gamification: badges, levels, and farmer progress

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/achievement.dart';

/// Achievements state provider
final achievementsProvider = StateNotifierProvider<AchievementsNotifier, AchievementsState>((ref) {
  return AchievementsNotifier();
});

class AchievementsState {
  final bool isLoading;
  final FarmerLevel currentLevel;
  final List<Achievement> achievements;
  final int totalXP;
  final int xpToNextLevel;

  const AchievementsState({
    this.isLoading = false,
    required this.currentLevel,
    this.achievements = const [],
    this.totalXP = 0,
    this.xpToNextLevel = 500,
  });

  AchievementsState copyWith({
    bool? isLoading,
    FarmerLevel? currentLevel,
    List<Achievement>? achievements,
    int? totalXP,
    int? xpToNextLevel,
  }) {
    return AchievementsState(
      isLoading: isLoading ?? this.isLoading,
      currentLevel: currentLevel ?? this.currentLevel,
      achievements: achievements ?? this.achievements,
      totalXP: totalXP ?? this.totalXP,
      xpToNextLevel: xpToNextLevel ?? this.xpToNextLevel,
    );
  }

  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;
  double get progressPercent => totalXP / xpToNextLevel;
}

class AchievementsNotifier extends StateNotifier<AchievementsState> {
  AchievementsNotifier()
      : super(AchievementsState(
          currentLevel: const FarmerLevel(
            level: 5,
            title: 'Progressive Farmer',
            titleLocal: 'प्रगतशील शेतकरी',
            currentXP: 2650,
            xpToNextLevel: 3500,
            totalAchievements: 8,
            unlockedAchievements: 3,
          ),
        )) {
    loadAchievements();
  }

  final _uuid = const Uuid();

  Future<void> loadAchievements() async {
    state = state.copyWith(isLoading: true);
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockAchievements = _generateMockAchievements();
    
    state = state.copyWith(
      isLoading: false,
      achievements: mockAchievements,
      totalXP: 2650,
      xpToNextLevel: 3500,
    );
  }

  List<Achievement> _generateMockAchievements() {
    return [
      Achievement(
        id: _uuid.v4(),
        title: 'First Steps',
        titleLocal: 'पहिले पाऊल',
        description: 'Complete your profile and add your first farm',
        descriptionLocal: 'तुमचे प्रोफाइल पूर्ण करा आणि पहिले शेत जोडा',
        tier: AchievementTier.bronze,
        category: AchievementCategory.consistency,
        pointsValue: 50,
        targetValue: 1,
        currentProgress: 1,
        icon: '👣',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Crop Doctor',
        titleLocal: 'पीक डॉक्टर',
        description: 'Diagnose 10 crop diseases using AI',
        descriptionLocal: 'AI वापरून 10 पीक रोगांचे निदान करा',
        tier: AchievementTier.bronze,
        category: AchievementCategory.cropDoctor,
        pointsValue: 100,
        targetValue: 10,
        currentProgress: 10,
        icon: '🩺',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Community Helper',
        titleLocal: 'समुदाय मदतगार',
        description: 'Help 5 farmers with your answers',
        descriptionLocal: 'तुमच्या उत्तरांनी 5 शेतकऱ्यांना मदत करा',
        tier: AchievementTier.silver,
        category: AchievementCategory.community,
        pointsValue: 150,
        targetValue: 5,
        currentProgress: 5,
        icon: '🤝',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Expert Farmer',
        titleLocal: 'तज्ञ शेतकरी',
        description: 'Complete 50 calendar tasks',
        descriptionLocal: '50 कॅलेंडर कार्ये पूर्ण करा',
        tier: AchievementTier.silver,
        category: AchievementCategory.consistency,
        pointsValue: 200,
        targetValue: 50,
        currentProgress: 32,
        icon: '🧑‍🌾',
        isUnlocked: false,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Market Master',
        titleLocal: 'बाजार मास्टर',
        description: 'Complete 10 successful transactions',
        descriptionLocal: '10 यशस्वी व्यवहार पूर्ण करा',
        tier: AchievementTier.gold,
        category: AchievementCategory.market,
        pointsValue: 300,
        targetValue: 10,
        currentProgress: 4,
        icon: '💰',
        isUnlocked: false,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Water Warrior',
        titleLocal: 'जल योद्धा',
        description: 'Save 10,000 liters of water using smart irrigation',
        descriptionLocal: 'स्मार्ट सिंचन वापरून 10,000 लिटर पाणी वाचवा',
        tier: AchievementTier.gold,
        category: AchievementCategory.sustainability,
        pointsValue: 250,
        targetValue: 10000,
        currentProgress: 6500,
        icon: '💧',
        isUnlocked: false,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Knowledge Seeker',
        titleLocal: 'ज्ञान शोधक',
        description: 'Read 25 articles from the knowledge base',
        descriptionLocal: 'ज्ञानकोशातील 25 लेख वाचा',
        tier: AchievementTier.bronze,
        category: AchievementCategory.learning,
        pointsValue: 100,
        targetValue: 25,
        currentProgress: 12,
        icon: '📚',
        isUnlocked: false,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Legendary Farmer',
        titleLocal: 'महान शेतकरी',
        description: 'Reach Level 10 and become a verified expert',
        descriptionLocal: 'Level 10 पोहोचा आणि सत्यापित तज्ञ व्हा',
        tier: AchievementTier.platinum,
        category: AchievementCategory.special,
        pointsValue: 500,
        targetValue: 10,
        currentProgress: 5,
        icon: '👑',
        isUnlocked: false,
      ),
    ];
  }
}

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(achievementsProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      body: CustomScrollView(
        slivers: [
          // Header with Level Card
          SliverAppBar(
            expandedHeight: 280,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber[600]!,
                      Colors.orange[700]!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Achievements',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Level Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.amber[400]!,
                                          Colors.orange[600]!,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        '🌾',
                                        style: TextStyle(fontSize: 32),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Level ${state.currentLevel.level}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.orange,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          state.currentLevel.title,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.slate800,
                                          ),
                                        ),
                                        Text(
                                          state.currentLevel.titleLocal,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppTheme.slate500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        '${state.totalXP}',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.slate800,
                                        ),
                                      ),
                                      const Text(
                                        'XP',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.orange,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Progress Bar
                              Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Progress to Level ${state.currentLevel.level + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.slate500,
                                        ),
                                      ),
                                      Text(
                                        '${state.totalXP}/${state.xpToNextLevel} XP',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.slate700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: state.progressPercent,
                                      minHeight: 10,
                                      backgroundColor: AppTheme.slate100,
                                      valueColor: AlwaysStoppedAnimation(Colors.orange[600]),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Stats Row
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: '🏆',
                      label: 'Unlocked',
                      value: '${state.unlockedCount}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: '🎯',
                      label: 'Total',
                      value: '${state.achievements.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: '⭐',
                      label: 'XP Earned',
                      value: '${state.totalXP}',
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Achievements Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'All Achievements',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.slate800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Achievements List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final achievement = state.achievements[index];
                return _buildAchievementCard(achievement);
              },
              childCount: state.achievements.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.slate800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.slate500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    final isUnlocked = achievement.isUnlocked;
    final hasProgress = achievement.targetValue > 0;
    final progress = hasProgress
        ? achievement.currentProgress / achievement.targetValue
        : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isUnlocked
            ? Border.all(color: _getTierColor(achievement.tier).withOpacity(0.3), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Achievement Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? _getTierColor(achievement.tier).withOpacity(0.2)
                  : AppTheme.slate100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: TextStyle(
                  fontSize: 28,
                  color: isUnlocked ? null : Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Achievement Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        achievement.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: isUnlocked ? AppTheme.slate800 : AppTheme.slate400,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _getTierColor(achievement.tier).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        achievement.tier.displayName,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _getTierColor(achievement.tier),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.slate500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hasProgress && !isUnlocked) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: AppTheme.slate100,
                            valueColor: AlwaysStoppedAnimation(
                              _getTierColor(achievement.tier),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${achievement.currentProgress}/${achievement.targetValue}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.slate600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // XP Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isUnlocked ? Colors.amber.withOpacity(0.2) : AppTheme.slate100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  '+${achievement.pointsValue}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isUnlocked ? Colors.amber[700] : AppTheme.slate400,
                  ),
                ),
                Text(
                  'XP',
                  style: TextStyle(
                    fontSize: 10,
                    color: isUnlocked ? Colors.amber[700] : AppTheme.slate400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getTierColor(AchievementTier tier) {
    switch (tier) {
      case AchievementTier.bronze:
        return Colors.brown;
      case AchievementTier.silver:
        return Colors.blueGrey;
      case AchievementTier.gold:
        return Colors.amber;
      case AchievementTier.platinum:
        return Colors.purple;
      case AchievementTier.diamond:
        return Colors.cyan;
    }
  }
}
