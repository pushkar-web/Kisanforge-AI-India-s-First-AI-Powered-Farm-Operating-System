/// KisanForge AI - Community Comment Model
/// Data model for community forum comments

import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'community_comment.g.dart';

@HiveType(typeId: 11)
class CommunityComment extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String postId;

  @HiveField(2)
  final String authorId;

  @HiveField(3)
  final String authorName;

  @HiveField(4)
  final String? authorAvatarUrl;

  @HiveField(5)
  final String content;

  @HiveField(6)
  final int likesCount;

  @HiveField(7)
  final bool isLikedByUser;

  @HiveField(8)
  final String? replyToId;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  final bool isExpertReply;

  const CommunityComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.content,
    this.likesCount = 0,
    this.isLikedByUser = false,
    this.replyToId,
    required this.createdAt,
    this.isExpertReply = false,
  });

  CommunityComment copyWith({
    String? id,
    String? postId,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    int? likesCount,
    bool? isLikedByUser,
    String? replyToId,
    DateTime? createdAt,
    bool? isExpertReply,
  }) {
    return CommunityComment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      likesCount: likesCount ?? this.likesCount,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
      replyToId: replyToId ?? this.replyToId,
      createdAt: createdAt ?? this.createdAt,
      isExpertReply: isExpertReply ?? this.isExpertReply,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'likesCount': likesCount,
      'isLikedByUser': isLikedByUser,
      'replyToId': replyToId,
      'createdAt': createdAt.toIso8601String(),
      'isExpertReply': isExpertReply,
    };
  }

  factory CommunityComment.fromJson(Map<String, dynamic> json) {
    return CommunityComment(
      id: json['id'] as String,
      postId: json['postId'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      content: json['content'] as String,
      likesCount: json['likesCount'] as int? ?? 0,
      isLikedByUser: json['isLikedByUser'] as bool? ?? false,
      replyToId: json['replyToId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isExpertReply: json['isExpertReply'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        postId,
        authorId,
        authorName,
        authorAvatarUrl,
        content,
        likesCount,
        isLikedByUser,
        replyToId,
        createdAt,
        isExpertReply,
      ];
}
