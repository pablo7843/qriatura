import 'package:flutter/material.dart';

class Styles {

  static const Color primaryColor = Color(0xFF3D5AFE);
  // ---------- Padding ----------
  static const double screenPadding = 25.0;

  // ---------- Textos ----------
  static final TextStyle title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle subtitle = TextStyle(
    fontSize: 16,
    height: 1.4,
  );

  static final TextStyle homeTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static final TextStyle homeSubtitle = TextStyle(
    fontSize: 16,
    color: Colors.white70,
  );

  // ---------- Contenedores ----------
  static BoxDecoration card(Color color) => BoxDecoration(
    color: color.withOpacity(0.08),
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: color, width: 2),
    boxShadow: [
      BoxShadow(
        color: color.withOpacity(0.3),
        blurRadius: 12,
        offset: const Offset(0, 5),
      ),
    ],
  );

  static BoxDecoration circleHome() => BoxDecoration(
    color: Colors.white.withOpacity(0.2),
    shape: BoxShape.circle,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.2),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  );

  // ---------- Botones ----------
  static ButtonStyle elevatedButton(Color color) =>
      ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 25),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: color.withOpacity(0.9),
        shadowColor: color.withOpacity(0.5),
        elevation: 8,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      );
}
