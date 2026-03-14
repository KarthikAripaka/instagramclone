// lib/widgets/carousel_media.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'pinch_to_zoom.dart';

class CarouselMedia extends StatefulWidget {
  final List<String> imageUrls;

  const CarouselMedia({super.key, required this.imageUrls});

  @override
  State<CarouselMedia> createState() => _CarouselMediaState();
}

class _CarouselMediaState extends State<CarouselMedia> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CarouselMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrls != widget.imageUrls) {
      _currentPage = 0;
      _pageController.jumpToPage(0);
    }
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.length == 1) {
      return _SingleImage(imageUrl: widget.imageUrls.first);
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: _onPageChanged,
            itemCount: widget.imageUrls.length,
            itemBuilder: (context, index) {
              return PinchToZoomWidget(
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrls[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  memCacheWidth: 1080,
                  memCacheHeight: 600,
                  placeholder: (context, url) => const _ImageShimmer(),
                  errorWidget: (context, url, error) => const _ImageError(),
                  fadeInDuration: const Duration(milliseconds: 200),
                ),
              );
            },
          ),
        ),
        Positioned(
          bottom: 12,
          child: SmoothPageIndicator(
            controller: _pageController,
            count: widget.imageUrls.length,
            effect: const WormEffect(
              dotWidth: 6,
              dotHeight: 6,
              activeDotColor: Color(0xFF0095F6),
              dotColor: Colors.white60,
              spacing: 4,
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_currentPage + 1}/${widget.imageUrls.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SingleImage extends StatelessWidget {
  final String imageUrl;

  const _SingleImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return PinchToZoomWidget(
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 300,
        memCacheWidth: 1080,
        memCacheHeight: 600,
        placeholder: (context, url) => const _ImageShimmer(),
        errorWidget: (context, url, error) => const _ImageError(),
        fadeInDuration: const Duration(milliseconds: 200),
      ),
    );
  }
}

class _ImageShimmer extends StatelessWidget {
  const _ImageShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE0E0E0),
      highlightColor: const Color(0xFFF5F5F5),
      child: Container(
        width: double.infinity,
        height: 300,
        color: Colors.white,
      ),
    );
  }
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 300,
      color: const Color(0xFFF5F5F5),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image_outlined, color: Color(0xFFDBDBDB), size: 48),
          SizedBox(height: 8),
          Text(
            'Image unavailable',
            style: TextStyle(color: Color(0xFF8E8E8E), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
