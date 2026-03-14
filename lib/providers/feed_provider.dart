// lib/providers/feed_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_repository.dart';

// Feed State
enum FeedStatus { initial, loading, loaded, error, paginating }

class FeedState {
  final List<PostModel> posts;
  final FeedStatus status;
  final String? errorMessage;
  final int currentPage;
  final bool hasReachedMax;

  const FeedState({
    this.posts = const [],
    this.status = FeedStatus.initial,
    this.errorMessage,
    this.currentPage = 0,
    this.hasReachedMax = false,
  });

  FeedState copyWith({
    List<PostModel>? posts,
    FeedStatus? status,
    String? errorMessage,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      status: status ?? this.status,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FeedState) return false;
    return posts == other.posts &&
        status == other.status &&
        errorMessage == other.errorMessage &&
        currentPage == other.currentPage &&
        hasReachedMax == other.hasReachedMax;
  }

  @override
  int get hashCode => Object.hash(
        posts,
        status,
        errorMessage,
        currentPage,
        hasReachedMax,
      );
}

// Feed Notifier
class FeedNotifier extends StateNotifier<FeedState> {
  final PostRepository _repository;

  FeedNotifier(this._repository) : super(const FeedState());

  Future<void> loadInitialFeed() async {
    if (state.status == FeedStatus.loading) return;

    state = state.copyWith(status: FeedStatus.loading);

    try {
      final posts = await _repository.fetchPage(1);
      state = state.copyWith(
        posts: posts,
        status: FeedStatus.loaded,
        currentPage: 1,
        hasReachedMax: false,
      );
    } catch (e) {
      state = state.copyWith(
        status: FeedStatus.error,
        errorMessage: 'Failed to load feed. Please try again.',
      );
    }
  }

  Future<void> fetchNextPage() async {
    if (state.status == FeedStatus.paginating ||
        state.status == FeedStatus.loading ||
        state.hasReachedMax) {
      return;
    }

    state = state.copyWith(status: FeedStatus.paginating);

    try {
      final nextPage = state.currentPage + 1;
      final newPosts = await _repository.fetchPage(nextPage);

      if (newPosts.isEmpty) {
        state = state.copyWith(
          status: FeedStatus.loaded,
          hasReachedMax: true,
        );
        return;
      }

      state = state.copyWith(
        posts: [...state.posts, ...newPosts],
        status: FeedStatus.loaded,
        currentPage: nextPage,
        hasReachedMax: nextPage >= 5,
      );
    } catch (e) {
      state = state.copyWith(
        status: FeedStatus.loaded,
      );
    }
  }

  void toggleLike(String postId) {
    final posts = state.posts;
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    final post = posts[index];
    final newIsLiked = !post.isLiked;
    final updatedPosts = [
      ...posts.sublist(0, index),
      post.copyWith(
        isLiked: newIsLiked,
        likes: newIsLiked ? post.likes + 1 : post.likes - 1,
      ),
      ...posts.sublist(index + 1),
    ];

    state = state.copyWith(posts: updatedPosts);
  }

  void toggleSave(String postId) {
    final posts = state.posts;
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    final post = posts[index];
    final updatedPosts = [
      ...posts.sublist(0, index),
      post.copyWith(isSaved: !post.isSaved),
      ...posts.sublist(index + 1),
    ];

    state = state.copyWith(posts: updatedPosts);
  }

  Future<void> refresh() async {
    state = const FeedState();
    await loadInitialFeed();
  }
}

// Providers
final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  final repository = ref.watch(postRepositoryProvider);
  return FeedNotifier(repository);
});

final storiesProvider = Provider<List<StoryModel>>((ref) {
  final repository = ref.watch(postRepositoryProvider);
  return repository.getStories();
});
