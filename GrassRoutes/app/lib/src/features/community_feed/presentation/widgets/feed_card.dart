import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/post_model.dart';
import '../../data/feed_repository.dart';

class FeedCard extends ConsumerWidget {
  final Post post;

  const FeedCard({
    super.key,
    required this.post,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isBookmarked = ref.watch(bookmarksProvider).contains(post.id);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.onSurface.withOpacity(0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Tier, Time
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  _getIconForTier(),
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getColorForTier(theme).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getTierString(),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 11,
                              color: _getColorForTier(theme),
                            ),
                          ),
                        ),
                        ...post.badges.map((badge) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.tertiary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 11,
                              color: theme.colorScheme.tertiary,
                            ),
                          ),
                        )),
                        Text(
                          '• ${post.timeAgo}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.more_horiz_rounded),
                color: theme.colorScheme.onSurface.withOpacity(0.4),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => _buildPostOptionsSheet(context, ref),
                  );
                },
              )
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Content
          Text(
            post.content,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.5,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Footer: Actions (Like, Comment/DM, Bookmark)
          Row(
            children: [
              _LikeButton(post: post),
              const SizedBox(width: 24),
              InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  // Route to a chat with the actual post author
                  context.push('/chat/${post.authorId}?name=${Uri.encodeComponent(post.authorName)}');
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, size: 20, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 6),
                      Text(
                        'Secure DM',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isBookmarked
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withOpacity(0.4),
                ),
                iconSize: 20,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  ref.read(bookmarksProvider.notifier).toggle(post.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBookmarked ? 'Removed from bookmarks' : 'Saved to your bookmarks',
                      ),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: theme.colorScheme.primary,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              )
            ],
          )
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, curve: Curves.easeOut).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
  }

  String _getTierString() {
    return post.isVerifiedBusiness ? 'Small Business' : 'Participant';
  }

  Widget _buildPostOptionsSheet(BuildContext context, WidgetRef ref) {
    return Consumer(
      builder: (context, ref, _) {
        final isUnfollowed = ref.watch(unfollowedProvider).contains(post.authorName);
        final isAuthor = FirebaseAuth.instance.currentUser?.uid == post.authorId;

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.share_rounded),
                title: const Text('Share Post'),
                onTap: () {
                  Navigator.pop(context);
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => _buildShareSheet(ctx),
                  );
                },
              ),
              if (isAuthor)
                ListTile(
                  leading: Icon(Icons.check_circle_outline_rounded, color: Theme.of(context).colorScheme.primary),
                  title: Text('Mark as Completed', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(feedRepositoryProvider).markCompleted(post.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Post marked as completed.'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              if (post.isVerifiedBusiness && !isAuthor)
                ListTile(
                  leading: Icon(
                    isUnfollowed ? Icons.person_add_rounded : Icons.person_remove_rounded,
                  ),
                  title: Text(isUnfollowed ? 'Follow ${post.authorName}' : 'Unfollow ${post.authorName}'),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(unfollowedProvider.notifier).toggle(post.authorName);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isUnfollowed
                              ? 'You are now following ${post.authorName}'
                              : 'You unfollowed ${post.authorName}',
                        ),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              if (!isAuthor)
                ListTile(
                  leading: Icon(Icons.flag_rounded, color: Theme.of(context).colorScheme.error),
                  title: Text('Report', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  onTap: () {
                    Navigator.pop(context);
                    _showReportDialog(context);
                  },
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareSheet(BuildContext context) {
    final theme = Theme.of(context);
    final shareOptions = [
      (icon: Icons.link_rounded, label: 'Copy Link'),
      (icon: Icons.message_rounded, label: 'Share via DM'),
      (icon: Icons.share_rounded, label: 'More Options'),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Share Post',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ...shareOptions.map((opt) => ListTile(
            leading: Icon(opt.icon, color: theme.colorScheme.primary),
            title: Text(opt.label),
            onTap: () {
              Navigator.pop(context);
              if (opt.label == 'Copy Link') {
                Clipboard.setData(ClipboardData(
                  text: 'grassroutes://post/${post.id}',
                ));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Link copied to clipboard!'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    backgroundColor: theme.colorScheme.primary,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    final reasons = [
      'Spam or misleading',
      'Hate speech or harassment',
      'Misinformation',
      'Inappropriate content',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Report Post', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Why are you reporting this post?',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),
            ...reasons.map((reason) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(reason),
              leading: Icon(Icons.circle_outlined, size: 18, color: Theme.of(context).colorScheme.primary),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Report submitted. Thank you for keeping our community safe.'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  IconData _getIconForTier() {
    if (post.isVerifiedBusiness) return Icons.storefront_rounded;
    return Icons.person_rounded;
  }

  Color _getColorForTier(ThemeData theme) {
    if (post.isVerifiedBusiness) return Colors.blueAccent;
    return theme.colorScheme.primary;
  }
}

class _LikeButton extends ConsumerStatefulWidget {
  final Post post;
  
  const _LikeButton({required this.post});

  @override
  ConsumerState<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends ConsumerState<_LikeButton> {
  bool isLiked = false;

  void _toggleLike() {
    HapticFeedback.mediumImpact();
    
    setState(() {
      isLiked = !isLiked;
    });

    if (isLiked) {
      ref.read(feedRepositoryProvider).likePost(widget.post.id);
    } else {
      ref.read(feedRepositoryProvider).unlikePost(widget.post.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isLiked ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.5);
    final icon = isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded;
    
    // Optimistic UI: add +1 locally if liked
    final displayLikes = widget.post.likes + (isLiked ? 1 : 0);

    return InkWell(
      onTap: _toggleLike,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color)
                .animate(target: isLiked ? 1 : 0)
                .scaleXY(end: 1.2, duration: 150.ms, curve: Curves.easeOut)
                .then()
                .scaleXY(end: 1.0, duration: 150.ms, curve: Curves.easeIn),
            const SizedBox(width: 6),
            Text(
              displayLikes.toString(),
              style: theme.textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: isLiked ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
