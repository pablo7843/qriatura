import 'package:flutter/material.dart';

import '../core/analysis.dart';
import '../core/creature.dart';
import 'theme.dart';

/// Draws a creature. It breathes, looks around and blinks unless the phone asks for less motion.
class CreatureView extends StatefulWidget {
  const CreatureView(this.content, this.temper, {super.key, this.size = 72, this.isAlive = false});

  final String content;
  final RiskLevel? temper;
  final double size;
  final bool isAlive;

  @override
  State<CreatureView> createState() => _CreatureViewState();
}

class _CreatureViewState extends State<CreatureView> with SingleTickerProviderStateMixin {
  late var _creature = Creature(widget.content, widget.temper);
  late final _life = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void didUpdateWidget(CreatureView old) {
    super.didUpdateWidget(old);
    if (old.content != widget.content || old.temper != widget.temper) {
      _creature = Creature(widget.content, widget.temper);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.isAlive || MediaQuery.disableAnimationsOf(context)) {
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
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(size: Size.square(widget.size), painter: _CreaturePainter(_creature, _life)),
      );
}

class _CreaturePainter extends CustomPainter {
  _CreaturePainter(this.creature, this.life) : super(repaint: life);

  final Creature creature;
  final Animation<double> life;

  @override
  void paint(Canvas canvas, Size size) {
    const n = Creature.size;
    final cell = size.width / n;
    final (body, shade, accent) = creature.colors;
    final paint = Paint()..isAntiAlias = false;
    final step = (life.value * 24).floor();

    void draw(int x, int y, Cell kind) {
      final color = switch (kind) {
        Cell.none => null,
        Cell.ink => ink,
        Cell.body => Color(body),
        Cell.shade => Color(shade),
        Cell.accent => Color(accent),
        Cell.white => Colors.white,
        Cell.eye => const Color(0xFFFFE14D),
        Cell.tongue => const Color(0xFFFF6B8B),
      };
      if (color == null) return;
      // Half a cell up while it breathes in. The feet stay, and the last row of the body stretches
      final isUp = life.isAnimating && step % 4 >= 2;
      final top = isUp && y < 21 ? y - .5 : y;
      final bottom = isUp && y < 20 ? y + .5 : y + 1;
      canvas.drawRect(
        Rect.fromLTRB(
          (x * cell).floorToDouble(),
          (top * cell).floorToDouble(),
          ((x + 1) * cell).ceilToDouble(),
          (bottom * cell).ceilToDouble(),
        ),
        paint..color = color,
      );
    }

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        draw(x, y, creature.at(x, y));
      }
    }
    final look = switch (step) { >= 5 && < 9 => (1, 0), >= 12 && < 16 => (-1, 0), >= 19 && < 21 => (0, 1), _ => (0, 0) };
    for (final (x, y, kind) in creature.eyes(look: look, isBlinking: life.isAnimating && (step == 10 || step == 22))) {
      draw(x, y, kind);
    }
  }

  @override
  bool shouldRepaint(_CreaturePainter old) => old.creature != creature;
}
