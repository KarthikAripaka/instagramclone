// lib/widgets/pinch_to_zoom.dart

import 'package:flutter/material.dart';

class PinchToZoomWidget extends StatefulWidget {
  final Widget child;

  const PinchToZoomWidget({super.key, required this.child});

  @override
  State<PinchToZoomWidget> createState() => _PinchToZoomWidgetState();
}

class _PinchToZoomWidgetState extends State<PinchToZoomWidget>
    with SingleTickerProviderStateMixin {
  OverlayEntry? _overlayEntry;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _focalPoint = Offset.zero;
  bool _isZooming = false;

  final GlobalKey _childKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _animationController.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    if (details.pointerCount < 2) return;
    _previousScale = _scale;
    _focalPoint = details.focalPoint;
    _isZooming = true;
    _showOverlay();
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (!_isZooming) return;
    final newScale = (_previousScale * details.scale).clamp(1.0, 5.0);
    setState(() {
      _scale = newScale;
    });
    _updateOverlay();
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (!_isZooming) return;
    _isZooming = false;
    _animateBack();
  }

  Rect _getChildRect() {
    final renderBox =
        _childKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return Rect.zero;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    return Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height);
  }

  void _showOverlay() {
    _removeOverlay();
    final rect = _getChildRect();

    _overlayEntry = OverlayEntry(
      builder: (context) => _ZoomOverlay(
        rect: rect,
        scale: _scale,
        focalPoint: _focalPoint,
        child: widget.child,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _updateOverlay() {
    _overlayEntry?.markNeedsBuild();
  }

  void _animateBack() {
    final startScale = _scale;
    _scaleAnimation = Tween<double>(begin: startScale, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _scaleAnimation.addListener(() {
      setState(() {
        _scale = _scaleAnimation.value;
      });
      _updateOverlay();
    });

    _animationController.forward(from: 0).then((_) {
      _scale = 1.0;
      _removeOverlay();
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      child: Container(
        key: _childKey,
        child: _isZooming
            ? Opacity(opacity: 0, child: widget.child)
            : widget.child,
      ),
    );
  }
}

class _ZoomOverlay extends StatelessWidget {
  final Rect rect;
  final double scale;
  final Offset focalPoint;
  final Widget child;

  const _ZoomOverlay({
    required this.rect,
    required this.scale,
    required this.focalPoint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Darkening background
        AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          color: Colors.black.withValues(alpha: ((scale - 1) / 4).clamp(0.0, 0.7)),
        ),
        // Zoomed image
        Positioned(
          left: rect.left,
          top: rect.top,
          width: rect.width,
          height: rect.height,
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        ),
      ],
    );
  }
}
