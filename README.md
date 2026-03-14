# 📱 Instagram Feed Clone — Flutter

A pixel-perfect Instagram Home Feed clone built with Flutter and Riverpod, featuring smooth animations, infinite scroll, shimmer loading, and pinch-to-zoom gestures.

---

## 📸 Screenshots

| Feed Loading | Home Feed | Carousel Post |
|---|---|---|
| *(shimmer skeletons)* | *(scrollable feed)* | *(multi-image post)* |

---

## 🏗️ Architecture

```
lib/
├── main.dart                     # App entry point, ProviderScope
├── models/
│   └── post_model.dart           # PostModel, StoryModel data classes
├── services/
│   └── post_repository.dart      # Data layer: fetchPage(), getStories()
├── providers/
│   └── feed_provider.dart        # FeedState, FeedNotifier, Riverpod providers
├── widgets/
│   ├── top_bar.dart              # AppBar with logo + action icons
│   ├── story_tray.dart           # Horizontal stories scroll
│   ├── post_card.dart            # Full post card (header, media, actions, caption)
│   ├── carousel_media.dart       # Single image + multi-image carousel
│   ├── pinch_to_zoom.dart        # Overlay-based pinch-to-zoom gesture handler
│   ├── like_button.dart          # Animated like + bookmark buttons
│   └── shimmer_feed.dart         # Skeleton loading shimmer
└── screens/
    └── home_screen.dart          # Main screen with ListView + pagination logic
```

---

## 🧠 State Management — Why Riverpod?

**Riverpod** was chosen over Provider, BLoC, or GetX for these reasons:

- **Compile-time safety**: No `context.watch()` issues; providers are accessed via `ref`
- **No BuildContext dependency**: Providers can be created/read outside the widget tree
- **`StateNotifierProvider`** gives clean separation between state and logic
- **Easy testing**: providers can be overridden in tests without a widget tree
- **Auto-dispose + caching**: fine-grained control over provider lifecycles

The `FeedNotifier` manages a `FeedState` with five statuses: `initial`, `loading`, `loaded`, `error`, `paginating` — cleanly handling every UI case.

---

## ✅ Feature Checklist

- ✅ Instagram-style top bar (Dancing Script logo + icons)
- ✅ Horizontal stories tray with gradient ring (unseen) and grey ring (seen)
- ✅ Shimmer loading skeletons (3 post placeholders)
- ✅ Post cards with header, media, actions, like count, caption, comments, timestamp
- ✅ Carousel posts (2-3 images) with SmoothPageIndicator dots + page counter
- ✅ Single image posts (full-width)
- ✅ Animated like button with heart burst animation (like_button package)
- ✅ Animated bookmark button with scale animation
- ✅ Toggle like/save state in Riverpod provider
- ✅ Caption "more" expander
- ✅ "View all X comments" link
- ✅ Relative timestamps (timeago package)
- ✅ "Follow" button on non-followed accounts
- ✅ Comment + Share → "🚧 Coming soon!" SnackBar
- ✅ Infinite scroll with pagination (10 posts/page, max 5 pages)
- ✅ CircularProgressIndicator at bottom while paginating
- ✅ "You're all caught up 🎉" end-of-feed message
- ✅ Pull-to-refresh
- ✅ Pinch-to-zoom with OverlayEntry and AnimationController scale-back
- ✅ CachedNetworkImage with shimmer placeholder + broken image fallback
- ✅ RepaintBoundary around each PostCard
- ✅ ListView.builder (not ListView with children)
- ✅ const constructors throughout

---

## 🚀 Setup & Run

### Prerequisites
- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Android Studio / VS Code with Flutter extension

### Steps

```bash
# 1. Clone or download the project
git clone https://github.com/yourname/instagram_feed.git
cd instagram_feed

# 2. Install dependencies
flutter pub get

# 3. Run on a device/simulator
flutter run

# 4. (Optional) Build APK
flutter build apk --release
```

### Running on Web (limited — pinch-to-zoom uses OverlayEntry which works best on mobile)
```bash
flutter run -d chrome
```

---

## 📦 APK

A pre-built release APK can be found at:
```
build/app/outputs/flutter-apk/app-release.apk
```
After running `flutter build apk --release`.

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `hooks_riverpod` | Flutter Hooks + Riverpod integration |
| `cached_network_image` | Image caching + loading states |
| `shimmer` | Skeleton loading effect |
| `smooth_page_indicator` | Carousel dot indicators |
| `like_button` | Animated heart like button |
| `gap` | Clean spacing widget |
| `iconsax` | Instagram-style icon set |
| `google_fonts` | Dancing Script for logo |
| `timeago` | "2 hours ago" timestamps |

---

## 🎨 Design Specs

| Element | Value |
|---|---|
| Background | `#FFFFFF` |
| Primary text | `#000000`, 14px, w600 |
| Secondary text | `#8E8E8E`, 12px |
| Link/accent | `#0095F6` |
| Like red | `#ED4956` |
| Story gradient | `#F58529 → #DD2A7B → #8134AF → #515BD4` |
| Top bar height | 44px |
| Story tray height | 100px |
| Story avatar | 64px diameter |
| Post icons | 26px |

---

*Built with ❤️ using Flutter + Riverpod*
