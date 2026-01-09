// lib/widgets/scrolling_waveform.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/loop_section.dart'; // ✅ Import đúng

/// Advanced scrolling waveform with zoom and seek
class ScrollingWaveform extends StatefulWidget {
  final double currentTime;
  final double duration;
  final double? loopA;
  final double? loopB;
  final List<LoopSection> sections;
  final Function(double)? onSeek;
  final double height;

  const ScrollingWaveform({
    Key? key,
    required this.currentTime,
    required this.duration,
    this.loopA,
    this.loopB,
    this.sections = const [],
    this.onSeek,
    this.height = 200,
  }) : super(key: key);

  @override
  State<ScrollingWaveform> createState() => _ScrollingWaveformState();
}

class _ScrollingWaveformState extends State<ScrollingWaveform> {
  double _zoom = 1.0; // Pixels per second
  final ScrollController _scrollController = ScrollController();
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _zoom = 50; // Start with 50 pixels per second
  }

  @override
  void didUpdateWidget(ScrollingWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && widget.currentTime != oldWidget.currentTime) {
      _autoScroll();
    }
  }

  void _autoScroll() {
    if (_scrollController.hasClients) {
      final targetScroll = (widget.currentTime * _zoom) -
          (_scrollController.position.viewportDimension / 2);

      if (targetScroll >= 0 &&
          targetScroll <= _scrollController.position.maxScrollExtent) {
        _scrollController.animateTo(
          targetScroll,
          duration: const Duration(milliseconds: 100),
          curve: Curves.linear,
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalWidth = widget.duration * _zoom;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Stack(
        children: [
          // Scrollable waveform
          GestureDetector(
            onHorizontalDragStart: (_) => _isDragging = true,
            onHorizontalDragEnd: (_) => _isDragging = false,
            onTapUp: (details) => _handleTap(details.localPosition),
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: CustomPaint(
                size: Size(totalWidth, widget.height),
                painter: _ScrollingWaveformPainter(
                  currentTime: widget.currentTime,
                  duration: widget.duration,
                  zoom: _zoom,
                  loopA: widget.loopA,
                  loopB: widget.loopB,
                  sections: widget.sections,
                ),
              ),
            ),
          ),

          // Center playhead
          Center(
            child: Container(
              width: 2,
              height: widget.height,
              color: Colors.white,
            ),
          ),

          // Zoom controls
          Positioned(
            top: 8,
            right: 8,
            child: _buildZoomControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomControls() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                _zoom = (_zoom / 1.5).clamp(10.0, 500.0);
              });
            },
            icon: const Icon(Icons.zoom_out, size: 20),
            color: Colors.white70,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
          ),
          Text(
            '${(_zoom / 10).toStringAsFixed(0)}x',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _zoom = (_zoom * 1.5).clamp(10.0, 500.0);
              });
            },
            icon: const Icon(Icons.zoom_in, size: 20),
            color: Colors.white70,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
          ),
        ],
      ),
    );
  }

  void _handleTap(Offset localPosition) {
    if (widget.onSeek != null && _scrollController.hasClients) {
      final scrollOffset = _scrollController.offset;
      final tapX = scrollOffset + localPosition.dx;
      final time = tapX / _zoom;
      widget.onSeek!(time.clamp(0.0, widget.duration));
    }
  }
}

class _ScrollingWaveformPainter extends CustomPainter {
  final double currentTime;
  final double duration;
  final double zoom;
  final double? loopA;
  final double? loopB;
  final List<LoopSection> sections;

  _ScrollingWaveformPainter({
    required this.currentTime,
    required this.duration,
    required this.zoom,
    this.loopA,
    this.loopB,
    required this.sections,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw sections
    for (final section in sections) {
      _drawSection(canvas, size, section);
    }

    // Draw loop region
    if (loopA != null && loopB != null) {
      _drawLoopRegion(canvas, size);
    }

    // Draw waveform
    _drawWaveform(canvas, size);

    // Draw current position indicator
    _drawPlayhead(canvas, size);
  }

  void _drawSection(Canvas canvas, Size size, LoopSection section) {
    final startX = section.start * zoom;
    final endX = section.end * zoom;

    Color color;
    switch (section.difficulty) {
      case SectionDifficulty.hard:
        color = Colors.red.withOpacity(0.1);
        break;
      case SectionDifficulty.medium:
        color = Colors.yellow.withOpacity(0.1);
        break;
      case SectionDifficulty.easy:
        color = Colors.green.withOpacity(0.1);
        break;
      default:
        color = Colors.blue.withOpacity(0.1);
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(startX, 0, endX - startX, size.height),
      paint,
    );

    // Draw label
    final textPainter = TextPainter(
      text: TextSpan(
        text: section.label,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(startX + 8, 8));
  }

  void _drawLoopRegion(Canvas canvas, Size size) {
    final startX = loopA! * zoom;
    final endX = loopB! * zoom;

    final paint = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.2)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(startX, 0, endX - startX, size.height),
      paint,
    );

    // Draw markers
    _drawMarker(canvas, size, startX, Colors.red, 'A');
    _drawMarker(canvas, size, endX, Colors.green, 'B');
  }

  void _drawMarker(Canvas canvas, Size size, double x, Color color, String label) {
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      linePaint,
    );

    final circlePaint = Paint()..color = color;
    canvas.drawCircle(Offset(x, size.height - 20), 12, circlePaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, size.height - 20 - textPainter.height / 2),
    );
  }

  void _drawWaveform(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    final barWidth = zoom / 10;
    final barCount = (size.width / barWidth).ceil();
    final centerY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final x = i * barWidth;
      final time = x / zoom;

      // Generate pseudo-random height based on time
      final seed = (time * 1000).toInt();
      final random = math.Random(seed);
      final height = (random.nextDouble() * 0.6 + 0.2) * (size.height * 0.6);

      paint.color = time <= currentTime
          ? const Color(0xFF3B82F6)
          : const Color(0xFF334155);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + barWidth / 2, centerY),
            width: barWidth * 0.8,
            height: height,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  void _drawPlayhead(Canvas canvas, Size size) {
    final x = currentTime * zoom;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ScrollingWaveformPainter oldDelegate) {
    return oldDelegate.currentTime != currentTime ||
        oldDelegate.zoom != zoom;
  }
}