import 'package:cloud_firestore/cloud_firestore.dart';

enum PostCategory { community, smallBusiness, nonProfit, communityGroup }

class Post {
  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;
  final int likes;
  final bool isVerifiedBusiness;
  final PostCategory category;
  final bool isActive;
  final DateTime? expiresAt;
  final DateTime? lastConfirmedAt;
  final List<String> badges;

  Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.likes = 0,
    this.isVerifiedBusiness = false,
    this.category = PostCategory.community,
    this.isActive = true,
    this.expiresAt,
    this.lastConfirmedAt,
    this.badges = const [],
  });

  factory Post.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw StateError('Missing data for Post');
    }
    
    // Parse category
    final catString = data['category'] as String?;
    PostCategory parsedCategory = PostCategory.community;
    if (catString != null) {
      parsedCategory = PostCategory.values.firstWhere(
        (e) => e.toString().split('.').last == catString,
        orElse: () => PostCategory.community,
      );
    }

    return Post(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonymous Neighbor',
      content: data['content'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likes: (data['likes'] ?? 0).toInt(),
      isVerifiedBusiness: data['isVerifiedBusiness'] ?? false,
      category: parsedCategory,
      isActive: data['isActive'] ?? true,
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
      lastConfirmedAt: (data['lastConfirmedAt'] as Timestamp?)?.toDate(),
      badges: List<String>.from(data['badges'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'likes': likes,
      'isVerifiedBusiness': isVerifiedBusiness,
      'category': category.toString().split('.').last,
      'isActive': isActive,
      if (expiresAt != null) 'expiresAt': Timestamp.fromDate(expiresAt!),
      if (lastConfirmedAt != null) 'lastConfirmedAt': Timestamp.fromDate(lastConfirmedAt!),
      'badges': badges,
    };
  }

  // Helper method for UI timestamp logic
  String get timeAgo {
    final difference = DateTime.now().difference(createdAt);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  Post copyWith({int? likes}) {
    return Post(
      id: id,
      authorId: authorId,
      authorName: authorName,
      content: content,
      createdAt: createdAt,
      likes: likes ?? this.likes,
      isVerifiedBusiness: isVerifiedBusiness,
      category: category,
      isActive: isActive,
      expiresAt: expiresAt,
      lastConfirmedAt: lastConfirmedAt,
      badges: badges,
    );
  }
}
