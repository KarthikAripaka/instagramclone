// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../providers/feed_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/shimmer_feed.dart';
import '../widgets/story_tray.dart';
import '../widgets/top_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  late ScrollController _scrollController;
  static const double _paginationThreshold = 600.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(feedProvider.notifier).loadInitialFeed();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxExtent = _scrollController.position.maxScrollExtent;
    final currentExtent = _scrollController.position.pixels;

    if (currentExtent >= maxExtent - _paginationThreshold) {
      final feedState = ref.read(feedProvider);
      if (feedState.status == FeedStatus.loaded && !feedState.hasReachedMax) {
        ref.read(feedProvider.notifier).fetchNextPage();
      }
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(feedProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: Colors.black,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          cacheExtent: 1000,
          slivers: [
            const SliverAppBar(
              floating: true,
              snap: true,
              pinned: false,
              backgroundColor: Colors.white,
              elevation: 0,
              toolbarHeight: 44,
              title: TopBar(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 8),
            ),
            if (feedState.status == FeedStatus.loading ||
                feedState.status == FeedStatus.initial) ...[
              const SliverToBoxAdapter(child: _StorySeparator()),
              const SliverToBoxAdapter(child: ShimmerFeed()),
            ] else if (feedState.status == FeedStatus.error) ...[
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_outlined,
                            size: 64, color: Color(0xFF8E8E8E)),
                        const SizedBox(height: 16),
                        Text(
                          feedState.errorMessage ?? 'Something went wrong',
                          style: const TextStyle(
                              color: Color(0xFF8E8E8E), fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: _onRefresh,
                          child: const Text(
                            'Try Again',
                            style: TextStyle(
                              color: Color(0xFF0095F6),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ] else ...[
              const SliverToBoxAdapter(child: _StorySeparator()),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == feedState.posts.length) {
                      return _FeedFooter(
                        isPaginating: feedState.status == FeedStatus.paginating,
                        hasReachedMax: feedState.hasReachedMax,
                      );
                    }
                    final post = feedState.posts[index];
                    return PostCard(key: ValueKey(post.id), post: post);
                  },
                  childCount: feedState.posts.length + 1,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: true,
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color(0xFFDBDBDB),
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.black,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Iconsax.home_2, size: 26),
              activeIcon: Icon(Iconsax.home_15, size: 26),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Iconsax.search_normal, size: 26),
              activeIcon: Icon(Iconsax.search_normal, size: 26),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Iconsax.add_square, size: 26),
              activeIcon: Icon(Iconsax.add_square, size: 26),
              label: 'Add',
            ),
            BottomNavigationBarItem(
              icon: Icon(Iconsax.video_play, size: 26),
              activeIcon: Icon(Iconsax.video_play, size: 26),
              label: 'Reels',
            ),
            BottomNavigationBarItem(
              icon: Icon(Iconsax.user, size: 26),
              activeIcon: Icon(Iconsax.user, size: 26),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _StorySeparator extends StatelessWidget {
  const _StorySeparator();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        StoryTray(),
        Divider(height: 0.5, thickness: 0.5, color: Color(0xFFDBDBDB)),
      ],
    );
  }
}

class _FeedFooter extends StatelessWidget {
  final bool isPaginating;
  final bool hasReachedMax;

  const _FeedFooter({
    required this.isPaginating,
    required this.hasReachedMax,
  });

  @override
  Widget build(BuildContext context) {
    if (isPaginating) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(
            color: Colors.black,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (hasReachedMax) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Divider(color: Color(0xFFDBDBDB)),
            SizedBox(height: 16),
            Text(
              "You're all caught up 🎉",
              style: TextStyle(
                color: Color(0xFF8E8E8E),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'You have seen all new posts from the past 3 days.',
              style: TextStyle(
                color: Color(0xFF8E8E8E),
                fontSize: 12,
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      );
    }

    return const SizedBox(height: 20);
  }
}
