import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/creature.dart';
import 'theme.dart';

/// The code comes undone cell by cell and leaves the creature in view.
class Reveal extends StatefulWidget {
  const Reveal(this.content, {super.key, required this.color, required this.size, required this.child, this.isOpen = true});

  final String content;

  /// What is behind the creature.
  final Color color;
  final double size;
  final Widget child;

  /// While false, only the code is seen.
  final bool isOpen;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _open();
  }

  @override
  void didUpdateWidget(Reveal old) {
    super.didUpdateWidget(old);
    _open();
  }

  void _open() {
    if (!widget.isOpen) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _progress.value = 1;
    } else if (_progress.value == 0) {
      _progress.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: _RevealPainter(_progress, widget.content, widget.color),
        child: widget.child,
      );
}

class _RevealPainter extends CustomPainter {
  _RevealPainter(this.progress, String content, this.color) : super(repaint: progress) {
    try {
      _code = QrImage(QrCode.fromData(data: content, errorCorrectLevel: QrErrorCorrectLevel.L));
    } on InputTooLongException {
      _code = null;
    }
  }

  final Animation<double> progress;
  final Color color;
  late final QrImage? _code;

  @override
  void paint(Canvas canvas, Size size) {
    final code = _code;
    if (code == null || progress.isCompleted) return;
    // The first part is for recognising the code
    final gone = ((progress.value - .3) / .7).clamp(0.0, 1.0);
    const n = Creature.size;
    final cell = size.width / n;
    final module = size.width / code.moduleCount;
    final paint = Paint()..isAntiAlias = false;

    canvas.save();
    final left = Path();
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        // A fixed disorder: the same cells always go first
        if ((x * 73 + y * 151 + x * y * 31) % 97 / 97 >= gone) {
          left.addRect(Rect.fromLTWH(x * cell, y * cell, cell, cell).inflate(.5));
        }
      }
    }
    canvas
      ..clipPath(left, doAntiAlias: false)
      ..drawRect(Offset.zero & size, paint..color = color);
    paint.color = ink;
    for (var y = 0; y < code.moduleCount; y++) {
      for (var x = 0; x < code.moduleCount; x++) {
        if (code.isDark(y, x)) {
          canvas.drawRect(Rect.fromLTWH(x * module, y * module, module, module).inflate(.3), paint);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RevealPainter old) => old.color != color;
}
