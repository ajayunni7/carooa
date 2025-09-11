import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Widget to monitor and display performance metrics
class PerformanceMonitor extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final bool showOverlay;

  const PerformanceMonitor({
    super.key,
    required this.child,
    this.enabled = true,
    this.showOverlay = false,
  });

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor>
    with TickerProviderStateMixin {
  late Ticker _ticker;
  int _frameCount = 0;
  int _droppedFrames = 0;
  double _fps = 0.0;
  DateTime _lastTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _ticker = createTicker(_onTick);
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (!mounted) return;

    final now = DateTime.now();
    final delta = now.difference(_lastTime);

    _frameCount++;

    // Check for dropped frames (frames taking longer than 16.67ms for 60fps)
    if (delta.inMicroseconds > 16670) {
      _droppedFrames++;
    }

    // Calculate FPS every second
    if (_frameCount % 60 == 0) {
      final fps =
          _frameCount / (now.difference(_lastTime).inMilliseconds / 1000);
      setState(() {
        _fps = fps;
      });
      _frameCount = 0;
      _lastTime = now;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,
        if (widget.showOverlay)
          Positioned(
            top: 50,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'FPS: ${_fps.toStringAsFixed(1)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    'Dropped: $_droppedFrames',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Performance overlay that can be toggled on/off
class PerformanceOverlay extends StatefulWidget {
  final Widget child;

  const PerformanceOverlay({super.key, required this.child});

  @override
  State<PerformanceOverlay> createState() => _PerformanceOverlayState();
}

class _PerformanceOverlayState extends State<PerformanceOverlay> {
  bool _showOverlay = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PerformanceMonitor(
          enabled: true,
          showOverlay: _showOverlay,
          child: widget.child,
        ),
        Positioned(
          top: 10,
          right: 10,
          child: FloatingActionButton.small(
            onPressed: () {
              setState(() {
                _showOverlay = !_showOverlay;
              });
            },
            backgroundColor: Colors.black.withOpacity(0.7),
            child: Icon(
              _showOverlay ? Icons.visibility_off : Icons.visibility,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}




