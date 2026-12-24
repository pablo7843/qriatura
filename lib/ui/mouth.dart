import 'package:flutter/material.dart';

import 'theme.dart';

const _cell = 12.0;

/// The face of the app: two QR corners as eyes, and the camera as the mouth.
class Face extends StatefulWidget {
  const Face({super.key, required this.child});

  /// What is inside the mouth.
  final Widget child;

  @override
  State<Face> createState() => _FaceState();
}

class _FaceState extends State<Face> with SingleTickerProviderStateMixin {
  late final _life = AnimationController(vsync: this, duration: const Duration(seconds: 7));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _life.reset();
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(
            top: 4 * _cell,
            child: Material(
              color: ink,
              clipBehavior: Clip.antiAlias,
              shape: const PixelBorder(step: _cell, side: BorderSide(color: ink, width: _cell)),
              child: Padding(padding: const EdgeInsets.all(_cell - 1), child: widget.child),
            ),
          ),
          Positioned.fill(
            top: 4 * _cell,
            child: const IgnorePointer(child: CustomPaint(painter: _TeethPainter())),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(size: const Size.fromHeight(7 * _cell), painter: _EyesPainter(_life)),
              ),
            ),
          ),
        ],
      );
}

class _EyesPainter extends CustomPainter {
  _EyesPainter(this.life) : super(repaint: life);

  final Animation<double> life;

  @override
  void paint(Canvas canvas, Size size) {
    final step = (life.value * 28).floor();
    final (dx, dy) = switch (step) {
      >= 4 && < 8 => (-1, 1),
      >= 12 && < 16 => (1, 1),
      >= 19 && < 22 => (0, 1),
      _ => (0, 0),
    };
    final isBlinking = step == 10 || step == 24;
    final paint = Paint()..isAntiAlias = false;
    final middle = (size.width / 2).roundToDouble();
    for (final left in [middle - 8 * _cell, middle + _cell]) {
      void box(int x, int y, int w, int h, Color color) => canvas.drawRect(
            Rect.fromLTWH(left + x * _cell, y * _cell, w * _cell, h * _cell),
            paint..color = color,
          );
      box(0, 0, 7, 7, ink);
      if (isBlinking) {
        box(1, 1, 5, 4, violet);
        box(1, 5, 5, 1, Colors.white);
        continue;
      }
      box(1, 1, 5, 5, Colors.white);
      box(2 + dx, 2 + dy, 3, 3, ink);
      box(2 + dx, 2 + dy, 1, 1, Colors.white);
    }
  }

  @override
  bool shouldRepaint(_EyesPainter old) => false;
}

class _TeethPainter extends CustomPainter {
  const _TeethPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = false
      ..color = Colors.white;
    final columns = size.width ~/ _cell;
    void tooth(double x, double y, int rows, int direction) {
      for (var row = 0; row < rows; row++) {
        final width = (rows - row) * 2 - 1;
        canvas.drawRect(
          Rect.fromLTWH(x - width * _cell / 2, direction > 0 ? y + row * _cell : y - (row + 1) * _cell, width * _cell, _cell),
          paint,
        );
      }
    }

    // A big one at each side of the eyes, and two smaller ones below
    final width = columns * _cell;
    tooth(4.5 * _cell, _cell, 3, 1);
    tooth(width - 4.5 * _cell, _cell, 3, 1);
    tooth(8.5 * _cell, size.height - _cell, 2, -1);
    tooth(width - 8.5 * _cell, size.height - _cell, 2, -1);
  }

  @override
  bool shouldRepaint(_TeethPainter old) => false;
}
