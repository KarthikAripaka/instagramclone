// lib/widgets/like_button.dart

import 'package:flutter/material.dart';
import 'package:like_button/like_button.dart' as lb;

class AnimatedLikeButton extends StatelessWidget {
  final bool isLiked;
  final int likeCount;
  final Function(bool) onTap;

  const AnimatedLikeButton({
    super.key,
    required this.isLiked,
    required this.likeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return lb.LikeButton(
      size: 26,
      isLiked: isLiked,
      likeCount: null,
      circleColor: const lb.CircleColor(
        start: Color(0xFFFF6B6B),
        end: Color(0xFFFF0000),
      ),
      bubblesColor: const lb.BubblesColor(
        dotPrimaryColor: Color(0xFFFF0000),
        dotSecondaryColor: Color(0xFFFFB300),
      ),
      likeBuilder: (bool isLiked) {
        return Icon(
          isLiked ? Icons.favorite : Icons.favorite_border,
          color: isLiked ? const Color(0xFFED4956) : Colors.black,
          size: 26,
        );
      },
      onTap: (isLiked) async {
        onTap(isLiked);
        return !isLiked;
      },
    );
  }
}

class AnimatedBookmarkButton extends StatefulWidget {
  final bool isSaved;
  final VoidCallback onTap;

  const AnimatedBookmarkButton({
    super.key,
    required this.isSaved,
    required this.onTap,
  });

  @override
  State<AnimatedBookmarkButton> createState() => _AnimatedBookmarkButtonState();
}

class _AnimatedBookmarkButtonState extends State<AnimatedBookmarkButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.2), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 1),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Icon(
              widget.isSaved ? Icons.bookmark : Icons.bookmark_border,
              size: 26,
              color: Colors.black,
            ),
          );
        },
      ),
    );
  }
}
