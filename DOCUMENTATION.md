# Instagram Feed Flutter App - Code Documentation

## Overview
This is a Flutter-based Instagram feed clone that displays a social media feed with posts, stories, infinite scrolling pagination, and interactive elements like like/save buttons.

---

## Dependencies Used

### Core Flutter Packages
- **flutter/material.dart** - Material Design widgets and theming
- **flutter/services.dart** - System chrome configuration for status bar
- **flutter/riverpod/flutter_riverpod.dart** - State management using Riverpod

### Image & Media
- **cached_network_image/cached_network_image.dart** - Efficient image loading with caching
- **shimmer/shimmer.dart** - Loading placeholder animations

### UI Components
- **iconsax/iconsax.dart** - Modern icon pack
- **google_fonts/google_fonts.dart** - Custom font (Dancing Script for logo)
- **gap/gap.dart** - Spacing widget
- **timeago/timeago.dart** - Human-readable time formatting
- **like_button/like_button.dart** - Animated like button with bubbles effect
- **smooth_page_indicator/smooth_page_indicator.dart** - Carousel pagination dots

---

## File: lib/main.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1 | `import 'package:flutter/material.dart';` | Core Material widgets |
| 2 | `import 'package:flutter/services.dart';` | System UI configuration |
| 3 | `import 'package:flutter_riverpod/flutter_riverpod.dart';` | State management |
| 4 | `import 'screens/home_screen.dart';` | Main screen |
| 6-7 | `void main()` + `WidgetsFlutterBinding.ensureInitialized()` | App entry point, required before async operations |
| 9-16 | `SystemChrome.setPreferredOrientations` | Lock to portrait mode only |
| 17-24 | `SystemChrome.setSystemUIOverlayStyle` | Configure status bar (transparent, dark icons) and navigation bar (white, dark icons) |
| 26-31 | `runApp(ProviderScope(child: InstagramApp()))` | Bootstrap app with Riverpod |
| 33-68 | `class InstagramApp extends StatelessWidget` | Root widget |
| 38-66 | `MaterialApp` | App configuration |
| 39 | `title: 'Instagram'` | App title |
| 40 | `debugShowCheckedModeBanner: false` | Hide debug banner |
| 41-64 | `theme: ThemeData` | Material 3 theme with black seed color, light mode, white background |
| 48-57 | `appBarTheme` | Custom AppBar styling (transparent, no elevation) |
| 58-62 | `snackBarTheme` | Dark floating snackbars |
| 63 | `fontFamily: 'Roboto'` | Default font |
| 65 | `home: const HomeScreen()` | Entry screen |

---

## File: lib/models/post_model.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-30 | `class PostModel` | Data model for Instagram posts |
| 3-15 | Field declarations | id, username, userAvatar, imageUrls, caption, likes, isLiked, isSaved, timestamp, location, commentCount, isFollowing |
| 17-30 | Constructor | Required and optional parameters |
| 32-60 | `copyWith()` | Immutable update method |
| 63-76 | `class StoryModel` | Data model for stories |
| 63-76 | Fields | id, username, avatarUrl, isOwn, isSeen |

---

## File: lib/services/post_repository.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1 | `import 'package:flutter_riverpod/flutter_riverpod.dart';` | Riverpod provider |
| 2 | `import '../models/post_model.dart';` | Data models |
| 4-6 | `postRepositoryProvider` | Riverpod provider for repository |
| 8-162 | `class PostRepository` | Data layer for posts/stories |
| 9-10 | `_postsPerPage = 10`, `_maxPages = 5` | Pagination constants |
| 13-34 | `_photoIds` | Unsplash photo IDs for post images |
| 36-49 | `_avatarIds` | Unsplash photo IDs for user avatars |
| 51-64 | `_usernames` | Sample usernames |
| 66-77 | `_locations` | Sample locations |
| 79-90 | `_captions` | Sample post captions |
| 92-141 | `fetchPage(int page)` | Fetches paginated posts |
| 94 | `Future.delayed(Duration(milliseconds: 1500))` | Simulate network delay |
| 96 | `if (page > _maxPages) return []` | End of data check |
| 98 | `startIndex = (page - 1) * _postsPerPage` | Calculate offset |
| 101-137 | Loop to create posts | Generates 10 posts per page |
| 103-107 | Index calculations | Wrap around arrays using modulo |
| 110 | `isCarousel = globalIndex % 4 == 0` | Every 4th post has carousel |
| 111-121 | Image URLs | Single or carousel (3 images) |
| 123-136 | PostModel creation | Populate all fields with generated data |
| 141-161 | `getStories()` | Returns story list with "Your Story" + 10 users |

---

## File: lib/providers/feed_provider.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1 | `import 'package:flutter_riverpod/flutter_riverpod.dart';` | Riverpod state management |
| 2-3 | Model/service imports | PostModel and PostRepository |
| 5-8 | `enum FeedStatus` | State enum: initial, loading, loaded, error, paginating |
| 10-39 | `class FeedState` | Immutable state class |
| 10-15 | Fields | posts, status, errorMessage, currentPage, hasReachedMax |
| 17-23 | Constructor | Default values |
| 25-39 | `copyWith()` | Immutable update method |
| 41-59 | `operator ==`, `get hashCode` | Value equality for state comparison |
| 63-86 | `class FeedNotifier extends StateNotifier<FeedState>` | State management logic |
| 66 | Constructor | Initialize with empty state |
| 68-87 | `loadInitialFeed()` | Load first page |
| 69 | Guard clause | Prevent duplicate loading |
| 71 | Set loading status | Update state |
| 74 | Fetch posts | Call repository |
| 75-80 | Success handling | Update posts, status, page |
| 81-86 | Error handling | Set error state |
| 89-121 | `fetchNextPage()` | Pagination logic |
| 90-94 | Guard clauses | Prevent duplicate paginating |
| 96 | Set paginating status | Update state |
| 100 | Calculate next page | currentPage + 1 |
| 102-108 | Handle empty response | Mark as reached max |
| 110-115 | Append new posts | Spread existing + new posts |
| 116-120 | Error handling | Keep loaded status on error |
| 123-140 | `toggleLike(String postId)` | Toggle like state |
| 125-126 | Find post index | Locate post in list |
| 128-136 | Create new posts list | Toggle isLiked, adjust likes count |
| 139 | Update state | Trigger rebuild |
| 142-155 | `toggleSave(String postId)` | Toggle save state |
| 157-160 | `refresh()` | Reset and reload |
| 164-167 | `feedProvider` | StateNotifierProvider for feed |
| 169-172 | `storiesProvider` | Provider for stories list |

---

## File: lib/screens/home_screen.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-11 | Imports | Flutter, Riverpod, icons, providers, widgets |
| 13-17 | `class HomeScreen extends ConsumerStatefulWidget` | Main feed screen with state |
| 20-22 | State fields | _currentIndex (nav), _scrollController, _paginationThreshold |
| 26-33 | `initState()` | Initialize scroll controller, load feed on first frame |
| 32 | Add scroll listener | For infinite scroll |
| 36-40 | `dispose()` | Cleanup scroll controller |
| 42-54 | `_onScroll()` | Infinite scroll detection |
| 43 | `hasClients` check | Guard against detached controller |
| 45-46 | Get scroll position | maxScrollExtent and current pixels |
| 48-53 | Load more trigger | When near bottom AND not maxed AND loaded |
| 56-58 | `_onRefresh()` | Pull-to-refresh handler |
| 61-197 | `build()` method | Main UI |
| 62 | `ref.watch(feedProvider)` | Reactive state |
| 64-147 | `Scaffold` + `RefreshIndicator` | Pull-to-refresh wrapper |
| 69-146 | `CustomSliverAppBar` | For floating app bar |
| 70 | `ScrollController` | Attached for pagination |
| 71-73 | `AlwaysScrollableScrollPhysics` + `BouncingScrollPhysics` | iOS-style bounce |
| 74 | `cacheExtent: 1000` | Pre-load visible + nearby content |
| 76-84 | `SliverAppBar` | Instagram top bar with logo |
| 88-144 | Feed content by state | Loading, error, or loaded |
| 90-91 | Loading state | Story separator + shimmer |
| 92-124 | Error state | WiFi icon + message + retry button |
| 126-143 | Loaded state | Story separator + post list |
| 127-142 | `SliverList` with pagination footer | Posts + load more indicator |
| 130-134 | Footer logic | Show loading or "all caught up" |
| 148-195 | `BottomNavigationBar` | 5 tabs: Home, Search, Add, Reels, Profile |
| 157-194 | Navigation items | Iconsax icons for each tab |
| 200-212 | `_StorySeparator` | Story tray + divider |
| 214-267 | `_FeedFooter` | Pagination footer widget |

---

## File: lib/widgets/post_card.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-13 | Imports | CachedNetworkImage, Riverpod, gap, icons, timeago, models, providers |
| 15-22 | `class PostCard extends ConsumerStatefulWidget` | Individual post card |
| 24-25 | `_isExpanded` state | Caption expansion toggle |
| 27-39 | `_showComingSoon()` | Placeholder snackbar for unimplemented features |
| 42-65 | `build()` method | Post card layout |
| 45 | `RepaintBoundary` | Performance optimization |
| 49-59 | Post sections | Header, media, actions, likes, caption, comments, timestamp |
| 67-139 | `_PostHeader` | Username, avatar, location, follow button, menu |
| 142-155 | `_UserAvatar` | CircleAvatar with network image |
| 157-210 | `_ActionsRow` | Like, comment, send, save buttons |
| 163-175 | `_showComingSoon()` | Local snackbar helper |
| 183-189 | `AnimatedLikeButton` | Custom animated like with count |
| 213-220 | `_formatLikes()` | Format 1.2K, 1.5M notation |
| 222-240 | `_LikeCount` | Display formatted like count |
| 243-281 | `_Caption` | Username + caption with expand/collapse |
| 284-306 | `_CommentsRow` | "View all X comments" link |
| 309-327 | `_Timestamp` | Time ago formatted text |

---

## File: lib/widgets/story_tray.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-7 | Imports | CachedNetworkImage, Riverpod, models, providers |
| 9-33 | `class StoryTray extends ConsumerWidget` | Horizontal story list |
| 14 | `storiesProvider` | Watch stories from provider |
| 16-32 | `SizedBox` + `ListView.builder` | Horizontal scrolling list |
| 18 | `scrollDirection: Axis.horizontal` | Horizontal layout |
| 22 | `cacheExtent: 200` | Performance |
| 25-29 | Story items | Own story vs regular stories |
| 36-93 | `_OwnStoryItem` | "Your Story" with add button |
| 42-92 | Layout | Stack for gradient ring, avatar, add icon |
| 96-123 | `_StoryItem` | Regular story with username |
| 126-168 | `_StoryAvatar` | Gradient ring for unseen stories |
| 133 | `hasGradient = !story.isSeen` | Unseen stories have gradient |
| 141-152 | `LinearGradient` | Instagram-style gradient (orange, pink, purple, blue) |
| 155-166 | Inner white circle with avatar | Profile picture |

---

## File: lib/widgets/top_bar.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-5 | Imports | Material, Google Fonts, Iconsax |
| 7-16 | `class TopBar extends StatelessWidget implements PreferredSizeWidget` | Custom app bar |
| 20 | `preferredSize` | Fixed 44pt height |
| 24-72 | `build()` method | App bar layout |
| 30-38 | Leading: Add button | Create new post |
| 40-48 | Title: Instagram logo | Dancing Script font |
| 49-70 | Actions: Heart (notifications), Send (messages) |
| 75-87 | `_showComingSoon()` | Placeholder snackbar |

---

## File: lib/widgets/like_button.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-4 | Imports | Material, like_button package |
| 6-44 | `class AnimatedLikeButton` | Heart icon with animation |
| 20-43 | `lb.LikeButton` | Third-party like button |
| 24-31 | `circleColor`, `bubblesColor` | Red/orange animation colors |
| 32-37 | `likeBuilder` | Filled vs outline heart |
| 39-42 | `onTap` callback | Toggle like state |
| 47-109 | `class AnimatedBookmarkButton` | Save button with scale animation |
| 63-77 | `AnimationController` + `_scaleAnimation` | Three-step scale animation |
| 66-78 | `initState()` | Setup animation |
| 80-84 | `dispose()` | Cleanup |
| 86-89 | `_handleTap()` | Play animation, callback |
| 93-107 | `build()` with `AnimatedBuilder` | Scale transform on tap |

---

## File: lib/widgets/carousel_media.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-7 | Imports | CachedNetworkImage, shimmer, smooth_page_indicator, pinch_to_zoom |
| 9-15 | `class CarouselMedia` | Multi-image post support |
| 19-20 | `_pageController`, `_currentPage` | Page tracking |
| 22-26 | `initState()` | Initialize controller |
| 28-32 | `dispose()` | Cleanup |
| 35-41 | `didUpdateWidget()` | Reset on new images |
| 43-45 | `_onPageChanged()` | Update current page |
| 49-51 | Single image | Return simpler widget |
| 53-113 | Carousel stack | PageView + indicators |
| 57-77 | `PageView.builder` | Swipeable images |
| 64-75 | `PinchToZoomWidget` + `CachedNetworkImage` | Zoom + caching |
| 69-70 | `memCacheWidth/Height` | Memory optimization |
| 71-72 | Placeholder/error widgets | Shimmer + error icon |
| 79-92 | `SmoothPageIndicator` | Dot indicators |
| 84-90 | `WormEffect` | Instagram-style dot animation |
| 93-111 | Page counter badge | "1/3" overlay |
| 117-138 | `_SingleImage` | Non-carousel image with zoom |
| 140-155 | `_ImageShimmer` | Loading placeholder |
| 157-178 | `_ImageError` | Failed load display |

---

## File: lib/widgets/pinch_to_zoom.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-3 | Imports | Material |
| 5-136 | `class PinchToZoomWidget extends StatefulWidget` | Pinch-to-zoom gesture handler |
| 14-23 | State fields | overlayEntry, animationController, scale, previousScale, focalPoint, isZooming, childKey |
| 27-37 | `initState()` | Setup animation controller |
| 39-44 | `dispose()` | Cleanup overlay + controller |
| 46-52 | `_onScaleStart()` | Two-finger start detection |
| 54-61 | `_onScaleUpdate()` | Apply scale with clamp 1.0-5.0 |
| 63-67 | `_onScaleEnd()` | Animate back to 1.0 |
| 69-76 | `_getChildRect()` | Get widget bounds for overlay positioning |
| 78-92 | `_showOverlay()` | Create fullscreen zoom overlay |
| 94-96 | `_updateOverlay()` | Trigger rebuild |
| 98-115 | `_animateBack()` | Spring animation to normal |
| 117-120 | `_removeOverlay()` | Cleanup overlay |
| 124-135 | `build()` | GestureDetector wrapper |
| 130-132 | Hide original when zooming | Avoid double image |
| 138-173 | `_ZoomOverlay` | Fullscreen zoom display |
| 156-159 | Darkening background | Fade in based on scale |
| 161-170 | Positioned scaled image | Transform.scale over original position |

---

## File: lib/widgets/shimmer_feed.dart

| Line(s) | Code | Purpose |
|---------|------|---------|
| 1-2 | Imports | Material, shimmer |
| 4-16 | `class ShimmerFeed` | Loading skeleton for feed |
| 9-15 | `ListView.builder` | 3 placeholder posts |
| 10 | `NeverScrollableScrollPhysics` | Disable scrolling |
| 18-161 | `_ShimmerPostCard` | Individual skeleton card |
| 23-25 | `Shimmer.fromColors` | Base + highlight colors |
| 29-40 | Header row | Avatar + username + location + menu |
| 33-40 | Circle avatar placeholder | Gray circle |
| 42-65 | Username/location lines | Rectangular shimmer blocks |
| 76-80 | Image placeholder | Full-width gray rectangle |
| 81-119 | Action buttons | Three circle placeholders |
| 114-155 | Text lines | Multiple width rectangles |
| 152 | Bottom spacing | Extra gap |

---

## Architecture Summary

```
lib/
├── main.dart                    # App entry, MaterialApp setup, theme
├── models/
│   └── post_model.dart          # PostModel, StoryModel data classes
├── providers/
│   └── feed_provider.dart       # Riverpod state management (FeedNotifier, FeedState)
├── screens/
│   └── home_screen.dart        # Main feed screen with pagination
├── services/
│   └── post_repository.dart    # Mock data repository (Unsplash images)
└── widgets/
    ├── post_card.dart          # Individual post display
    ├── story_tray.dart         # Horizontal story list
    ├── top_bar.dart            # App bar with logo
    ├── like_button.dart        # Animated like/save buttons
    ├── carousel_media.dart     # Multi-image carousel
    ├── pinch_to_zoom.dart      # Gesture-based image zoom
    └── shimmer_feed.dart       # Loading placeholders
```

### State Management
- **Riverpod** with `StateNotifierProvider` for feed state
- `FeedNotifier` handles: loadInitialFeed, fetchNextPage, toggleLike, toggleSave, refresh

### Key Features
1. **Infinite Scroll** - Loads more when near bottom (600px threshold)
2. **Pull-to-Refresh** - RefreshIndicator triggers refresh()
3. **Pagination** - 10 posts per page, max 5 pages (50 posts)
4. **Image Caching** - CachedNetworkImage with memory optimization
5. **Pinch-to-Zoom** - Custom overlay-based zoom gesture
6. **Carousel** - PageView for multi-image posts with indicators
7. **Shimmer Loading** - Skeleton screens during load
8. **Stories** - Horizontal list with gradient rings for unseen
