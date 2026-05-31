import 'package:flutter/material.dart';

class Styles {
  static const Color primaryColor  = Color(0xFF3D5AFE);
  static const Color primaryDark   = Color(0xFF1A237E);
  static const Color primaryLight  = Color(0xFF8187FF);
  static const Color safeColor     = Color(0xFF00C853);
  static const Color warningColor  = Color(0xFFFF6D00);
  static const Color dangerColor   = Color(0xFFD50000);

  static const double screenPadding = 24.0;
  static const double cardRadius    = 20.0;

  static final TextStyle title = const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  static final TextStyle subtitle = const TextStyle(
    fontSize: 15,
    height: 1.5,
    letterSpacing: 0.1,
  );

  static final TextStyle homeTitle = const TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    letterSpacing: -0.5,
  );

  static final TextStyle homeSubtitle = const TextStyle(
    fontSize: 15,
    color: Colors.white70,
    height: 1.4,
  );

  static BoxDecoration card(Color color) => BoxDecoration(
    color: color.withOpacity(0.06),
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(color: color.withOpacity(0.3), width: 1.5),
    boxShadow: [
      BoxShadow(
        color: color.withOpacity(0.15),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration circleHome() => const BoxDecoration(
    color: Color(0x30FFFFFF),
    shape: BoxShape.circle,
  );

  static ButtonStyle elevatedButton(Color color) => ElevatedButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 28),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    backgroundColor: color,
    foregroundColor: Colors.white,
    shadowColor: color.withOpacity(0.4),
    elevation: 6,
    textStyle: const TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 16,
      letterSpacing: 0.3,
    ),
  );

  static InputDecoration fieldDecoration(
    BuildContext context,
    String label,
    IconData icon, {
    Widget? suffixIcon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: primaryColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: primaryColor.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.25)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: dangerColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: dangerColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
