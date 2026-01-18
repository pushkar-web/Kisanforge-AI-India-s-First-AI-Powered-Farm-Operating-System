/// KisanForge AI - Post Card Widget
/// Display card for community posts

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/community_post.dart';

class PostCard extends StatelessWidget {
  final CommunityPost post;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onShare;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onLike,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryGreen,
                            AppTheme.primaryGreen.withGreen(180),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          post.authorName.isNotEmpty
                              ? post.authorName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Author Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: AppTheme.slate800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: AppTheme.slate400,
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  post.location ?? 'India',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.slate500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 6),
                                width: 3,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppTheme.slate400,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(
                                _formatRelativeTime(post.createdAt),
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
                    // Category Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(post.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        PostCategory.getDisplayName(post.category),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _getCategoryColor(post.category),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  post.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.slate800,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Content Preview
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Text(
                  post.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.slate600,
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Tags
              if (post.tags.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: post.tags.take(3).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.slate100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#$tag',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.slate600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

              // Divider
              Divider(height: 1, color: AppTheme.slate100),

              // Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    // Like Button
                    TextButton.icon(
                      onPressed: onLike,
                      icon: Icon(
                        post.isLikedByUser
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 20,
                        color: post.isLikedByUser
                            ? Colors.red
                            : AppTheme.slate500,
                      ),
                      label: Text(
                        post.likesCount.toString(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: post.isLikedByUser
                              ? Colors.red
                              : AppTheme.slate600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.slate600,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                    // Comments
                    TextButton.icon(
                      onPressed: onTap,
                      icon: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                        color: AppTheme.slate500,
                      ),
                      label: Text(
                        '${post.commentsCount} replies',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.slate600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.slate600,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                    const Spacer(),
                    // Share
                    IconButton(
                      onPressed: onShare,
                      icon: Icon(
                        Icons.share_outlined,
                        size: 20,
                        color: AppTheme.slate500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(dateTime);
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case PostCategory.cropCare:
        return AppTheme.primaryGreen;
      case PostCategory.pestControl:
        return Colors.orange;
      case PostCategory.irrigation:
        return Colors.blue;
      case PostCategory.marketing:
        return Colors.purple;
      case PostCategory.equipment:
        return Colors.teal;
      case PostCategory.weather:
        return Colors.indigo;
      case PostCategory.government:
        return Colors.brown;
      case PostCategory.success:
        return Colors.amber[700]!;
      case PostCategory.question:
        return Colors.pink;
      case PostCategory.tip:
        return AppTheme.harvestGold;
      default:
        return AppTheme.slate600;
    }
  }
}
