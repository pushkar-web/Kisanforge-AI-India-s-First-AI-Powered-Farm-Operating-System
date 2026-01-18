/// KisanForge AI - Knowledge Base Screen
/// Farming guides, tutorials, and articles

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/knowledge_article.dart';

/// Knowledge state provider
final knowledgeProvider = StateNotifierProvider<KnowledgeNotifier, KnowledgeState>((ref) {
  return KnowledgeNotifier();
});

class KnowledgeState {
  final bool isLoading;
  final List<KnowledgeArticle> articles;
  final String? selectedCategory;
  final String searchQuery;

  const KnowledgeState({
    this.isLoading = false,
    this.articles = const [],
    this.selectedCategory,
    this.searchQuery = '',
  });

  KnowledgeState copyWith({
    bool? isLoading,
    List<KnowledgeArticle>? articles,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return KnowledgeState(
      isLoading: isLoading ?? this.isLoading,
      articles: articles ?? this.articles,
      selectedCategory: selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<KnowledgeArticle> get filteredArticles {
    var filtered = articles;
    if (selectedCategory != null) {
      filtered = filtered.where((a) => a.category == selectedCategory).toList();
    }
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((a) =>
          a.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          a.tags.any((t) => t.toLowerCase().contains(searchQuery.toLowerCase()))).toList();
    }
    return filtered;
  }

  List<KnowledgeArticle> get bookmarkedArticles =>
      articles.where((a) => a.isBookmarked).toList();
}

class KnowledgeNotifier extends StateNotifier<KnowledgeState> {
  KnowledgeNotifier() : super(const KnowledgeState()) {
    loadArticles();
  }

  final _uuid = const Uuid();

  Future<void> loadArticles() async {
    state = state.copyWith(isLoading: true);
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockArticles = _generateMockArticles();
    
    state = state.copyWith(
      isLoading: false,
      articles: mockArticles,
    );
  }

  void setCategory(String? category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleBookmark(String articleId) {
    final articles = state.articles.map((article) {
      if (article.id == articleId) {
        return article.copyWith(isBookmarked: !article.isBookmarked);
      }
      return article;
    }).toList();
    
    state = state.copyWith(articles: articles);
  }

  List<KnowledgeArticle> _generateMockArticles() {
    return [
      KnowledgeArticle(
        id: _uuid.v4(),
        title: 'Complete Guide to Cotton Farming',
        titleLocal: 'कापूस शेतीसाठी संपूर्ण मार्गदर्शक',
        summary: 'Everything you need to know about cotton farming from soil preparation to harvest.',
        content: 'Detailed content about cotton farming...',
        category: KnowledgeCategory.cropGuide,
        tags: ['cotton', 'bt_cotton', 'harvest'],
        thumbnailUrl: 'assets/images/cotton.jpg',
        readTimeMinutes: 15,
        authorName: 'Dr. Ramesh Patil',
        viewCount: 2340,
        publishedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      KnowledgeArticle(
        id: _uuid.v4(),
        title: 'Drip Irrigation Setup Guide',
        titleLocal: 'ठिबक सिंचन मार्गदर्शक',
        summary: 'Step-by-step guide to installing and maintaining drip irrigation system.',
        content: 'Detailed content about drip irrigation...',
        category: KnowledgeCategory.irrigation,
        tags: ['drip', 'water_saving', 'installation'],
        readTimeMinutes: 12,
        authorName: 'Irrigation Expert Panel',
        viewCount: 1890,
        videoUrl: 'https://youtube.com/watch?v=example',
        publishedAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      KnowledgeArticle(
        id: _uuid.v4(),
        title: 'Identifying Common Crop Diseases',
        titleLocal: 'सामान्य पिक रोग ओळखणे',
        summary: 'Visual guide to identifying and treating common plant diseases.',
        content: 'Detailed content about plant diseases...',
        category: KnowledgeCategory.pestManagement,
        tags: ['disease', 'identification', 'treatment'],
        readTimeMinutes: 20,
        authorName: 'Plant Pathology Dept.',
        viewCount: 3450,
        publishedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      KnowledgeArticle(
        id: _uuid.v4(),
        title: 'Organic Fertilizers for Better Yield',
        titleLocal: 'चांगल्या उत्पादनासाठी सेंद्रिय खते',
        summary: 'Learn how to make and use organic fertilizers for sustainable farming.',
        content: 'Detailed content about organic fertilizers...',
        category: KnowledgeCategory.organicFarming,
        tags: ['organic', 'fertilizer', 'composting'],
        readTimeMinutes: 10,
        authorName: 'Organic Farming Council',
        viewCount: 2100,
        publishedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      KnowledgeArticle(
        id: _uuid.v4(),
        title: 'Government Schemes for Farmers',
        titleLocal: 'शेतकऱ्यांसाठी सरकारी योजना',
        summary: 'Complete list of subsidies and schemes available for farmers.',
        content: 'Detailed content about government schemes...',
        category: KnowledgeCategory.govtSchemes,
        tags: ['subsidy', 'pm_kisan', 'schemes'],
        readTimeMinutes: 8,
        authorName: 'KisanForge Team',
        viewCount: 5670,
        isBookmarked: true,
        publishedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      KnowledgeArticle(
        id: _uuid.v4(),
        title: 'Soil Testing: Why and How',
        titleLocal: 'माती परीक्षण: का आणि कसे',
        summary: 'Understanding soil health and getting your soil tested.',
        content: 'Detailed content about soil testing...',
        category: KnowledgeCategory.soilHealth,
        tags: ['soil', 'testing', 'nutrients'],
        readTimeMinutes: 7,
        authorName: 'Soil Science Lab',
        viewCount: 1230,
        publishedAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
    ];
  }
}

class KnowledgeScreen extends ConsumerWidget {
  const KnowledgeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(knowledgeProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 165,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.indigo[400]!,
                      Colors.indigo[600]!,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Knowledge Base',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'ज्ञान भांडार',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Search Bar
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search articles...',
                              hintStyle: TextStyle(color: AppTheme.slate400),
                              border: InputBorder.none,
                              icon: Icon(Icons.search, color: AppTheme.slate400),
                            ),
                            onChanged: (value) {
                              ref.read(knowledgeProvider.notifier).setSearchQuery(value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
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
              const SizedBox(width: 8),
            ],
          ),

          // Category Chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  _buildCategoryChip(
                    ref,
                    label: 'All',
                    icon: Icons.dashboard_rounded,
                    isSelected: state.selectedCategory == null,
                    onTap: () => ref.read(knowledgeProvider.notifier).setCategory(null),
                  ),
                  ...KnowledgeCategory.all.map((cat) => _buildCategoryChip(
                    ref,
                    label: KnowledgeCategory.getDisplayName(cat),
                    icon: _getCategoryIcon(cat),
                    isSelected: state.selectedCategory == cat,
                    onTap: () => ref.read(knowledgeProvider.notifier).setCategory(cat),
                  )),
                ],
              ),
            ),
          ),

          // Featured Articles
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Featured Guides',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.slate800,
                ),
              ),
            ),
          ),

          // Articles Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= state.filteredArticles.length) return null;
                  return _buildArticleCard(context, ref, state.filteredArticles[index]);
                },
                childCount: state.filteredArticles.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    WidgetRef ref, {
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.indigo : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? Colors.indigo : AppTheme.slate200,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppTheme.slate600),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.slate700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArticleCard(BuildContext context, WidgetRef ref, KnowledgeArticle article) {
    return GestureDetector(
      onTap: () {
        // Navigate to article detail
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: _getCategoryColor(article.category).withOpacity(0.2),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      _getCategoryIcon(article.category),
                      size: 40,
                      color: _getCategoryColor(article.category),
                    ),
                  ),
                  // Bookmark Button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        ref.read(knowledgeProvider.notifier).toggleBookmark(article.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          article.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: article.isBookmarked
                              ? Colors.indigo
                              : AppTheme.slate400,
                        ),
                      ),
                    ),
                  ),
                  // Video Badge
                  if (article.videoUrl != null)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.play_arrow, size: 14, color: Colors.white),
                            SizedBox(width: 2),
                            Text(
                              'Video',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.slate800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 14, color: AppTheme.slate400),
                        const SizedBox(width: 4),
                        Text(
                          '${article.readTimeMinutes} min',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.slate500,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.visibility, size: 14, color: AppTheme.slate400),
                        const SizedBox(width: 4),
                        Text(
                          _formatCount(article.viewCount),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.slate500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case KnowledgeCategory.cropGuide:
        return Icons.grass_rounded;
      case KnowledgeCategory.pestManagement:
        return Icons.bug_report_rounded;
      case KnowledgeCategory.irrigation:
        return Icons.water_drop_rounded;
      case KnowledgeCategory.organicFarming:
        return Icons.eco_rounded;
      case KnowledgeCategory.govtSchemes:
        return Icons.account_balance_rounded;
      case KnowledgeCategory.soilHealth:
        return Icons.landscape_rounded;
      case KnowledgeCategory.marketTips:
        return Icons.trending_up_rounded;
      case KnowledgeCategory.weather:
        return Icons.cloud_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case KnowledgeCategory.cropGuide:
        return AppTheme.primaryGreen;
      case KnowledgeCategory.pestManagement:
        return Colors.orange;
      case KnowledgeCategory.irrigation:
        return Colors.blue;
      case KnowledgeCategory.organicFarming:
        return Colors.teal;
      case KnowledgeCategory.govtSchemes:
        return Colors.brown;
      case KnowledgeCategory.soilHealth:
        return Colors.amber;
      default:
        return Colors.indigo;
    }
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}
