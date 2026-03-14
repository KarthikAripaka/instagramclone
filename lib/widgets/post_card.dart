// lib/widgets/post_card.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../models/post_model.dart';
import '../providers/feed_provider.dart';
import 'carousel_media.dart';
import 'like_button.dart';

class PostCard extends ConsumerStatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  bool _isExpanded = false;

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '🚧 This feature is coming soon!',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFF262626),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PostHeader(post: post, onMenuTap: _showComingSoon),
          CarouselMedia(imageUrls: post.imageUrls),
          _ActionsRow(post: post, ref: ref),
          _LikeCount(likes: post.likes),
          _Caption(
            post: post,
            isExpanded: _isExpanded,
            onExpandTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          _CommentsRow(commentCount: post.commentCount, onTap: _showComingSoon),
          _Timestamp(timestamp: post.timestamp),
          const Gap(8),
        ],
      ),
    );
  }
}

class _PostHeader extends StatelessWidget {
  final PostModel post;
  final VoidCallback onMenuTap;

  const _PostHeader({required this.post, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _UserAvatar(avatarUrl: post.userAvatar),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.username,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                if (post.location != null)
                  Text(
                    post.location!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (!post.isFollowing) ...[
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      '🚧 This feature is coming soon!',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Color(0xFF262626),
                    duration: Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text(
                'Follow',
                style: TextStyle(
                  color: Color(0xFF0095F6),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Gap(12),
          ],
          GestureDetector(
            onTap: onMenuTap,
            child: const Icon(Icons.more_horiz, size: 20, color: Colors.black),
          ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final String avatarUrl;

  const _UserAvatar({required this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: const Color(0xFFE0E0E0),
      backgroundImage: CachedNetworkImageProvider(avatarUrl),
    );
  }
}

class _ActionsRow extends StatelessWidget {
  final PostModel post;
  final WidgetRef ref;

  const _ActionsRow({required this.post, required this.ref});

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '🚧 This feature is coming soon!',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFF262626),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          AnimatedLikeButton(
            isLiked: post.isLiked,
            likeCount: post.likes,
            onTap: (isLiked) {
              ref.read(feedProvider.notifier).toggleLike(post.id);
            },
          ),
          const Gap(12),
          GestureDetector(
            onTap: () => _showComingSoon(context),
            child: const Icon(Iconsax.message, size: 26, color: Colors.black),
          ),
          const Gap(12),
          GestureDetector(
            onTap: () => _showComingSoon(context),
            child: const Icon(Iconsax.send_2, size: 26, color: Colors.black),
          ),
          const Spacer(),
          AnimatedBookmarkButton(
            isSaved: post.isSaved,
            onTap: () {
              ref.read(feedProvider.notifier).toggleSave(post.id);
            },
          ),
        ],
      ),
    );
  }
}

String _formatLikes(int likes) {
  if (likes >= 1000000) {
    return '${(likes / 1000000).toStringAsFixed(1)}M likes';
  } else if (likes >= 1000) {
    return '${(likes / 1000).toStringAsFixed(1)}K likes';
  }
  return '$likes likes';
}

class _LikeCount extends StatelessWidget {
  final int likes;

  const _LikeCount({required this.likes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        _formatLikes(likes),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  final PostModel post;
  final bool isExpanded;
  final VoidCallback onExpandTap;

  const _Caption({
    required this.post,
    required this.isExpanded,
    required this.onExpandTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: GestureDetector(
        onTap: onExpandTap,
        child: RichText(
          maxLines: isExpanded ? null : 2,
          overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          text: TextSpan(
            style: const TextStyle(fontSize: 14, color: Colors.black),
            children: [
              TextSpan(
                text: '${post.username} ',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: post.caption),
              if (!isExpanded)
                const TextSpan(
                  text: '... more',
                  style: TextStyle(color: Color(0xFF8E8E8E)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentsRow extends StatelessWidget {
  final int commentCount;
  final VoidCallback onTap;

  const _CommentsRow({required this.commentCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (commentCount == 0) return const SizedBox.shrink();
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Text(
          'View all $commentCount comments',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF8E8E8E),
          ),
        ),
      ),
    );
  }
}

class _Timestamp extends StatelessWidget {
  final DateTime timestamp;

  const _Timestamp({required this.timestamp});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        timeago.format(timestamp).toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          color: Color(0xFF8E8E8E),
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
