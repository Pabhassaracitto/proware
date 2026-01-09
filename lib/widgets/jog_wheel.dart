import 'package:flutter/material.dart';

class JogWheel extends StatefulWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final Color color;
  final String unit;

  const JogWheel({
    Key? key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    required this.color,
    required this.unit,
  }) : super(key: key);

  @override
  State<JogWheel> createState() => _JogWheelState();
}

class _JogWheelState extends State<JogWheel> {
  bool _isDragging = false;
  double _startX = 0;
  double _startValue = 0;
  Offset? _dragPosition;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label
        Text(
          widget.label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: Color(0xFF64748B),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),

        // Jog Wheel Track
        GestureDetector(
          onHorizontalDragStart: (details) {
            setState(() {
              _isDragging = true;
              _startX = details.globalPosition.dx;
              _startValue = widget.value;
              _dragPosition = details.globalPosition;
            });
          },
          onHorizontalDragUpdate: (details) {
            setState(() {
              _dragPosition = details.globalPosition;
              final delta = details.globalPosition.dx - _startX;
              final sensitivity = (widget.max - widget.min) / 500;
              final newValue = (_startValue + delta * sensitivity)
                  .clamp(widget.min, widget.max);
              widget.onChanged(newValue);
            });
          },
          onHorizontalDragEnd: (_) {
            setState(() {
              _isDragging = false;
              _dragPosition = null;
            });
          },
          child: Container(
            width: 200,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF020617),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Stack(
              children: [
                // Tick marks
                CustomPaint(
                  size: const Size(200, 48),
                  painter: _JogTicksPainter(
                    value: widget.value,
                    min: widget.min,
                    max: widget.max,
                  ),
                ),
                // Center line
                Center(
                  child: Container(
                    width: 2,
                    height: 48,
                    color: widget.color,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Value display
        Text(
          '${widget.value.toStringAsFixed(2)}${widget.unit}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: widget.color,
            letterSpacing: 1,
          ),
        ),

        // Floating drag value
        if (_isDragging && _dragPosition != null)
          Positioned(
            left: _dragPosition!.dx - 40,
            top: _dragPosition!.dy - 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Text(
                '${widget.value.toStringAsFixed(2)}${widget.unit}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: widget.color,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _JogTicksPainter extends CustomPainter {
  final double value;
  final double min;
  final double max;

  _JogTicksPainter({
    required this.value,
    required this.min,
    required this.max,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF475569)
      ..strokeWidth = 1;

    final percentage = (value - min) / (max - min);
    final offset = (percentage * size.width) - (size.width / 2);

    for (int i = 0; i < 60; i++) {
      final x = (i * 6.0) - offset;
      if (x >= 0 && x <= size.width) {
        final height = i % 5 == 0 ? 20.0 : 8.0;
        canvas.drawLine(
          Offset(x, (size.height - height) / 2),
          Offset(x, (size.height + height) / 2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_JogTicksPainter oldDelegate) =>
      value != oldDelegate.value;
}