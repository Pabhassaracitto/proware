import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Simple waveform display widget
class WaveformDisplay extends StatefulWidget {
  final double currentTime;
  final double duration;
  final double? loopA;
  final double? loopB;
  final VoidCallback? onTap;

  const WaveformDisplay({
    Key? key,
    required this.currentTime,
    required this.duration,
    this.loopA,
    this.loopB,
    this.onTap,
  }) : super(key: key);

  @override
  State<WaveformDisplay> createState() => _WaveformDisplayState();
}

class _WaveformDisplayState extends State<WaveformDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.05),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Animated waveform background
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _WaveformPainter(
                      progress: widget.currentTime / (widget.duration + 0.01),
                      animation: _controller.value,
                      loopA: widget.loopA,
                      loopB: widget.loopB,
                      duration: widget.duration,
                    ),
                    size: Size.infinite,
                  );
                },
              ),

              // Time display
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(widget.currentTime),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '/ ${_formatTime(widget.duration)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Progress bar at bottom
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildProgressBar(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = widget.duration > 0
        ? widget.currentTime / widget.duration
        : 0.0;

    return Container(
      height: 4,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3B82F6),
            const Color(0xFF3B82F6).withOpacity(0.3),
          ],
          stops: [progress.clamp(0.0, 1.0), progress.clamp(0.0, 1.0)],
        ),
      ),
    );
  }

  String _formatTime(double seconds) {
    final minutes = (seconds / 60).floor();
    final secs = (seconds % 60).floor();
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

class _WaveformPainter extends CustomPainter {
  final double progress;
  final double animation;
  final double? loopA;
  final double? loopB;
  final double duration;

  _WaveformPainter({
    required this.progress,
    required this.animation,
    this.loopA,
    this.loopB,
    required this.duration,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw loop regions
    if (loopA != null && loopB != null && duration > 0) {
      final startX = (loopA! / duration) * size.width;
      final endX = (loopB! / duration) * size.width;

      final loopPaint = Paint()
        ..color = const Color(0xFF3B82F6).withOpacity(0.2)
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(startX, 0, endX - startX, size.height),
        loopPaint,
      );
    }

    // Draw animated waveform bars
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    const barCount = 100;
    final barWidth = size.width / barCount;
    final centerY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final x = i * barWidth;
      final barProgress = i / barCount;

      // Create wave pattern
      final wave = math.sin((barProgress * math.pi * 4) + (animation * math.pi * 2));
      final height = (wave.abs() * 0.3 + 0.1) * size.height;

      // Color based on progress
      if (barProgress <= progress) {
        paint.color = const Color(0xFF3B82F6);
      } else {
        paint.color = const Color(0xFF334155);
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + barWidth / 2, centerY),
            width: barWidth * 0.6,
            height: height,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
    }

    // Draw loop markers
    if (loopA != null && duration > 0) {
      _drawMarker(canvas, size, loopA!, Colors.red, 'A');
    }
    if (loopB != null && duration > 0) {
      _drawMarker(canvas, size, loopB!, Colors.green, 'B');
    }
  }

  void _drawMarker(Canvas canvas, Size size, double time, Color color, String label) {
    final x = (time / duration) * size.width;

    // Vertical line
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      linePaint,
    );

    // Label circle
    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(x, 16),
      12,
      circlePaint,
    );

    // Label text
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
      Offset(x - textPainter.width / 2, 16 - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(_WaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.animation != animation;
  }
}