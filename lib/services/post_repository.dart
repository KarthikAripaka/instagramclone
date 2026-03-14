// lib/services/post_repository.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';

final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepository();
});

class PostRepository {
  static const int _postsPerPage = 10;
  static const int _maxPages = 5;

  // 15+ unique Unsplash photo IDs for variety
  static const List<String> _photoIds = [
    '1506905925346-21bda4d32df4', // mountains
    '1501854140801-50d01698950b', // nature
    '1518020382113-a7e8fc38eac9', // forest
    '1470770841072-f978cf4d019e', // lake
    '1464822759023-fed622ff2c3b', // sunset
    '1500534314209-a25ddb2bd429', // city
    '1519985176271-adb1088fa94c', // architecture
    '1507003211169-0a1dd7228f2d', // portrait
    '1438761681033-6461ffad8d80', // portrait woman
    '1494790108377-be9c29b29330', // portrait man
    '1517841905240-472988babdf9', // street
    '1476514525535-07fb3b4ae5f1', // beach
    '1504701954957-2010ec3bcec1', // food
    '1473093295043-cdd812d0e601', // coffee
    '1493246507139-91e8fad9978e', // travel
    '1544005313-94ddf0286df2', // lifestyle
    '1529665253569-6a2ab3f63bef', // fashion
    '1522202176988-66273c2fd55f', // people
    '1488426862026-3ee34a7d66df', // art
    '1531746020798-e6953c6e8e04', // abstract
  ];

  static const List<String> _avatarIds = [
    '1535713875002-d1d0cf377fde',
    '1494790108377-be9c29b29330',
    '1527980965255-d3b416303d12',
    '1438761681033-6461ffad8d80',
    '1507003211169-0a1dd7228f2d',
    '1472099645785-5658abf4ff4e',
    '1500648767791-00dcc994a43e',
    '1522075469751-3a6694fb2f61',
    '1554151228-14d9def656e4',
    '1547425260-76bcadfb4f2c',
    '1530268729831-4b0b9e170218',
    '1489424731084-a3d5f7c3e5b6',
  ];

  static const List<String> _usernames = [
    'alex.travels',
    'sarah_photo',
    'mike.adventures',
    'luna_creative',
    'james.world',
    'emma_lifestyle',
    'david_lens',
    'sofia.art',
    'noah_explores',
    'lily.designs',
    'ethan_shots',
    'ava_wanderlust',
  ];

  static const List<String> _locations = [
    'Paris, France',
    'Tokyo, Japan',
    'New York, USA',
    'Bali, Indonesia',
    'London, UK',
    'Barcelona, Spain',
    'Sydney, Australia',
    'Dubai, UAE',
    'Amsterdam, Netherlands',
    'Rome, Italy',
  ];

  static const List<String> _captions = [
    'Golden hour never disappoints 🌅 Life is better when you stop and appreciate the small moments that make it beautiful.',
    'Exploring new places and finding hidden gems along the way. Adventure awaits around every corner! ✨ #travel #explore',
    'Sometimes the best therapy is a long walk in nature 🌿 Grateful for moments like these.',
    'Coffee and creativity go hand in hand ☕ Working on something exciting — stay tuned!',
    'The world is a book and those who do not travel read only one page. 📖 #wanderlust',
    'Chasing sunsets and living my best life 🧡 What a beautiful evening!',
    'Every picture tells a story. What story does this one tell you? 📸',
    'Finding beauty in the ordinary. Sometimes you just need to slow down and look around. 🌸',
    'New city, new adventures, new memories to cherish forever! 🗺️ #citylife',
    'The mountains are calling and I must go 🏔️ There is something magical about being up high.',
  ];

  Future<List<PostModel>> fetchPage(int page) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1500));

    if (page > _maxPages) return [];

    final startIndex = (page - 1) * _postsPerPage;
    final List<PostModel> posts = [];

    for (int i = 0; i < _postsPerPage; i++) {
      final globalIndex = startIndex + i;
      final photoIndex = globalIndex % _photoIds.length;
      final userIndex = globalIndex % _usernames.length;
      final avatarIndex = globalIndex % _avatarIds.length;
      final captionIndex = globalIndex % _captions.length;
      final locationIndex = globalIndex % _locations.length;

      // Some posts have carousels (2-3 images)
      final isCarousel = (globalIndex % 4 == 0);
      final imageUrls = isCarousel
          ? [
              'https://images.unsplash.com/photo-${_photoIds[photoIndex]}?w=800&q=80',
              'https://images.unsplash.com/photo-${_photoIds[(photoIndex + 1) % _photoIds.length]}?w=800&q=80',
              'https://images.unsplash.com/photo-${_photoIds[(photoIndex + 2) % _photoIds.length]}?w=800&q=80',
            ]
          : [
              'https://images.unsplash.com/photo-${_photoIds[photoIndex]}?w=800&q=80',
            ];

      posts.add(PostModel(
        id: 'post_$globalIndex',
        username: _usernames[userIndex],
        userAvatar:
            'https://images.unsplash.com/photo-${_avatarIds[avatarIndex]}?w=150&h=150&fit=crop&q=80',
        imageUrls: imageUrls,
        caption: _captions[captionIndex],
        likes: 1000 + (globalIndex * 137 % 49000),
        isLiked: globalIndex % 5 == 0,
        isSaved: globalIndex % 7 == 0,
        timestamp: DateTime.now().subtract(Duration(hours: globalIndex + 1)),
        location: _locations[locationIndex],
        commentCount: 10 + (globalIndex * 23 % 890),
        isFollowing: globalIndex % 3 == 0,
      ));
    }

    return posts;
  }

  List<StoryModel> getStories() {
    return [
      const StoryModel(
        id: 'own',
        username: 'Your Story',
        avatarUrl: '',
        isOwn: true,
        isSeen: false,
      ),
      ...List.generate(10, (index) {
        return StoryModel(
          id: 'story_$index',
          username: _usernames[index % _usernames.length],
          avatarUrl:
              'https://images.unsplash.com/photo-${_avatarIds[index % _avatarIds.length]}?w=150&h=150&fit=crop&q=80',
          isOwn: false,
          isSeen: index > 5,
        );
      }),
    ];
  }
}
