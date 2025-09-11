import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Performance optimization utilities for Flutter apps
class PerformanceUtils {
  /// Debounce function to limit the rate of function calls
  static void debounce(
    String tag,
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _debounceTimers[tag]?.cancel();
    _debounceTimers[tag] = Timer(delay, callback);
  }

  static final Map<String, Timer> _debounceTimers = {};

  /// Throttle function to limit function calls to once per duration
  static void throttle(
    String tag,
    VoidCallback callback, {
    Duration duration = const Duration(milliseconds: 100),
  }) {
    final now = DateTime.now();
    final lastCall = _throttleTimestamps[tag];

    if (lastCall == null || now.difference(lastCall) >= duration) {
      _throttleTimestamps[tag] = now;
      callback();
    }
  }

  static final Map<String, DateTime> _throttleTimestamps = {};

  /// Schedule a frame callback for better performance
  static void scheduleFrameCallback(VoidCallback callback) {
    SchedulerBinding.instance.addPostFrameCallback((_) => callback());
  }

  /// Clear all timers and timestamps
  static void clearAll() {
    _debounceTimers.values.forEach((timer) => timer.cancel());
    _debounceTimers.clear();
    _throttleTimestamps.clear();
  }
}

/// Widget that provides performance optimizations
class PerformanceOptimizedWidget extends StatefulWidget {
  final Widget child;
  final bool enableRepaintBoundary;
  final bool enableAutomaticKeepAlive;

  const PerformanceOptimizedWidget({
    super.key,
    required this.child,
    this.enableRepaintBoundary = true,
    this.enableAutomaticKeepAlive = false,
  });

  @override
  State<PerformanceOptimizedWidget> createState() =>
      _PerformanceOptimizedWidgetState();
}

class _PerformanceOptimizedWidgetState extends State<PerformanceOptimizedWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => widget.enableAutomaticKeepAlive;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    Widget child = widget.child;

    if (widget.enableRepaintBoundary) {
      child = RepaintBoundary(child: child);
    }

    return child;
  }
}

/// Optimized image widget with caching and memory management
class OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const OptimizedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder:
          (context, url) =>
              placeholder ??
              Container(
                color: Colors.grey[200],
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                  ),
                ),
              ),
      errorWidget:
          (context, url, error) =>
              errorWidget ??
              Container(
                color: Colors.grey[200],
                child: const Icon(Icons.error_outline, color: Colors.grey),
              ),
      memCacheWidth: width?.toInt(),
      memCacheHeight: height?.toInt(),
    );
  }
}
