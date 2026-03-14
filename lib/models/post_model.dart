// lib/models/post_model.dart

class PostModel {
  final String id;
  final String username;
  final String userAvatar;
  final List<String> imageUrls;
  final String caption;
  final int likes;
  final bool isLiked;
  final bool isSaved;
  final DateTime timestamp;
  final String? location;
  final int commentCount;
  final bool isFollowing;

  const PostModel({
    required this.id,
    required this.username,
    required this.userAvatar,
    required this.imageUrls,
    required this.caption,
    required this.likes,
    required this.isLiked,
    required this.isSaved,
    required this.timestamp,
    this.location,
    required this.commentCount,
    this.isFollowing = false,
  });

  PostModel copyWith({
    String? id,
    String? username,
    String? userAvatar,
    List<String>? imageUrls,
    String? caption,
    int? likes,
    bool? isLiked,
    bool? isSaved,
    DateTime? timestamp,
    String? location,
    int? commentCount,
    bool? isFollowing,
  }) {
    return PostModel(
      id: id ?? this.id,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      imageUrls: imageUrls ?? this.imageUrls,
      caption: caption ?? this.caption,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      commentCount: commentCount ?? this.commentCount,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

class StoryModel {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isOwn;
  final bool isSeen;

  const StoryModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isOwn = false,
    this.isSeen = false,
  });
}
