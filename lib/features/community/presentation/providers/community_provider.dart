/// KisanForge AI - Community Provider
/// State management for community forum

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../data/models/community_post.dart';
import '../../../../data/models/community_comment.dart';

/// Community state
class CommunityState {
  final List<CommunityPost> posts;
  final List<CommunityComment> comments;
  final String? selectedCategory;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  const CommunityState({
    this.posts = const [],
    this.comments = const [],
    this.selectedCategory,
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
  });

  CommunityState copyWith({
    List<CommunityPost>? posts,
    List<CommunityComment>? comments,
    String? selectedCategory,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return CommunityState(
      posts: posts ?? this.posts,
      comments: comments ?? this.comments,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<CommunityPost> get filteredPosts {
    var filtered = posts;
    if (selectedCategory != null && selectedCategory!.isNotEmpty) {
      filtered = filtered.where((p) => p.category == selectedCategory).toList();
    }
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((p) =>
          p.title.toLowerCase().contains(query) ||
          p.content.toLowerCase().contains(query) ||
          p.tags.any((t) => t.toLowerCase().contains(query))).toList();
    }
    return filtered;
  }
}

/// Community notifier
class CommunityNotifier extends StateNotifier<CommunityState> {
  CommunityNotifier() : super(const CommunityState()) {
    loadPosts();
  }

  final _uuid = const Uuid();

  Future<void> loadPosts() async {
    state = state.copyWith(isLoading: true);
    
    // Simulated data - in production, this would fetch from API/local storage
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockPosts = _generateMockPosts();
    
    state = state.copyWith(
      posts: mockPosts,
      isLoading: false,
    );
  }

  void setCategory(String? category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> createPost({
    required String title,
    required String content,
    required String category,
    List<String> tags = const [],
    List<String> imageUrls = const [],
  }) async {
    state = state.copyWith(isLoading: true);
    
    final newPost = CommunityPost(
      id: _uuid.v4(),
      authorId: 'current_user',
      authorName: 'राजेश पाटील',
      title: title,
      content: content,
      category: category,
      tags: tags,
      imageUrls: imageUrls,
      createdAt: DateTime.now(),
      language: 'mr',
      location: 'Nashik, Maharashtra',
    );
    
    await Future.delayed(const Duration(milliseconds: 300));
    
    state = state.copyWith(
      posts: [newPost, ...state.posts],
      isLoading: false,
    );
  }

  Future<void> likePost(String postId) async {
    final posts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(
          isLikedByUser: !post.isLikedByUser,
          likesCount: post.isLikedByUser 
              ? post.likesCount - 1 
              : post.likesCount + 1,
        );
      }
      return post;
    }).toList();
    
    state = state.copyWith(posts: posts);
  }

  Future<void> loadComments(String postId) async {
    // In production, fetch comments for the specific post
    final mockComments = _generateMockComments(postId);
    state = state.copyWith(comments: mockComments);
  }

  Future<void> addComment(String postId, String content) async {
    final newComment = CommunityComment(
      id: _uuid.v4(),
      postId: postId,
      authorId: 'current_user',
      authorName: 'राजेश पाटील',
      content: content,
      createdAt: DateTime.now(),
    );
    
    state = state.copyWith(comments: [...state.comments, newComment]);
    
    // Update post comment count
    final posts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(commentsCount: post.commentsCount + 1);
      }
      return post;
    }).toList();
    
    state = state.copyWith(posts: posts);
  }

  List<CommunityPost> _generateMockPosts() {
    return [
      CommunityPost(
        id: _uuid.v4(),
        authorId: 'user1',
        authorName: 'सुरेश जाधव',
        title: 'कापसावरील गुलाबी बोंड अळीवर नियंत्रण',
        content: 'माझ्या शेतातील कापसावर गुलाबी बोंड अळीचा प्रादुर्भाव दिसत आहे. मी फेरोमोन सापळे लावले आहेत आणि निंबोळी अर्क फवारणी केली. कोणाला अजून काही उपाय माहित असल्यास सांगा.',
        category: PostCategory.pestControl,
        tags: ['cotton', 'pink_bollworm', 'pest'],
        likesCount: 24,
        commentsCount: 8,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        language: 'mr',
        location: 'Wardha, Maharashtra',
      ),
      CommunityPost(
        id: _uuid.v4(),
        authorId: 'user2',
        authorName: 'Priya Sharma',
        title: 'Best drip irrigation setup for tomatoes',
        content: 'I recently installed drip irrigation for my tomato farm. Water usage reduced by 40% and yield increased by 25%. Happy to share my setup details with anyone interested.',
        category: PostCategory.irrigation,
        tags: ['tomato', 'drip', 'water_saving'],
        likesCount: 45,
        commentsCount: 15,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        language: 'en',
        location: 'Nashik, Maharashtra',
      ),
      CommunityPost(
        id: _uuid.v4(),
        authorId: 'user3',
        authorName: 'अमित पाटील',
        title: 'PM-KISAN योजनेसाठी अर्ज कसा करावा?',
        content: 'नमस्कार, मला PM-KISAN योजनेसाठी अर्ज करायचा आहे. कोणी मार्गदर्शन करू शकेल का? कोणती कागदपत्रे लागतात?',
        category: PostCategory.government,
        tags: ['pm_kisan', 'subsidy', 'government'],
        likesCount: 12,
        commentsCount: 6,
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        language: 'mr',
        location: 'Pune, Maharashtra',
      ),
      CommunityPost(
        id: _uuid.v4(),
        authorId: 'user4',
        authorName: 'Ramesh Kumar',
        title: '🎉 Success Story: Organic farming increased my income by 50%',
        content: 'After 3 years of transitioning to organic farming, I am finally seeing amazing results. My expenses reduced and I get premium prices for my produce. Key was patience and building soil health naturally.',
        category: PostCategory.success,
        tags: ['organic', 'success', 'income'],
        likesCount: 89,
        commentsCount: 23,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        language: 'en',
        location: 'Sangli, Maharashtra',
      ),
      CommunityPost(
        id: _uuid.v4(),
        authorId: 'user5',
        authorName: 'किशोर भोसले',
        title: 'सोयाबीन पिवळे पडत आहे - मदत हवी',
        content: 'माझ्या सोयाबीनची पाने पिवळी पडत आहेत. मातीची तपासणी केली तर नायट्रोजन कमी आहे. काय करावे?',
        category: PostCategory.cropCare,
        tags: ['soybean', 'yellowing', 'nitrogen'],
        likesCount: 18,
        commentsCount: 11,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        language: 'mr',
        location: 'Latur, Maharashtra',
      ),
      CommunityPost(
        id: _uuid.v4(),
        authorId: 'user6',
        authorName: 'Meera Deshpande',
        title: 'Weather alert: Heavy rain expected next week',
        content: 'According to IMD, heavy rainfall is expected in Vidarbha region. Farmers with ready harvest should try to complete it soon. Also prepare water drainage channels.',
        category: PostCategory.weather,
        tags: ['weather', 'rain', 'harvest'],
        likesCount: 56,
        commentsCount: 7,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        language: 'en',
        location: 'Nagpur, Maharashtra',
      ),
    ];
  }

  List<CommunityComment> _generateMockComments(String postId) {
    return [
      CommunityComment(
        id: _uuid.v4(),
        postId: postId,
        authorId: 'user7',
        authorName: 'Dr. अनिल देशमुख',
        content: 'फेरोमोन सापळे खूप चांगले आहेत. तुम्ही ट्राइकोडर्मा देखील वापरू शकता.',
        likesCount: 5,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        isExpertReply: true,
      ),
      CommunityComment(
        id: _uuid.v4(),
        postId: postId,
        authorId: 'user8',
        authorName: 'विजय मोरे',
        content: 'मी देखील हाच समस्येला तोंड देत आहे. तुमचा उपाय माझ्या कामी आला.',
        likesCount: 2,
        createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      CommunityComment(
        id: _uuid.v4(),
        postId: postId,
        authorId: 'user9',
        authorName: 'Arun Patil',
        content: 'Which pheromone traps brand are you using? I want to try the same.',
        likesCount: 1,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];
  }
}

/// Community provider
final communityProvider =
    StateNotifierProvider<CommunityNotifier, CommunityState>((ref) {
  return CommunityNotifier();
});
