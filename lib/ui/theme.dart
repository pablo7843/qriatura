import 'package:flutter/material.dart';

import '../core/analysis.dart';

const pixelFont = 'Jersey 15';
const bodyFont = 'Bricolage Grotesque';

/// Almost black, for outlines and letters.
const ink = Color(0xFF17122B);

/// Corners cut in two small steps instead of a curve.
class PixelBorder extends OutlinedBorder {
  const PixelBorder({super.side, this.step = 3});

  final double step;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final Rect(left: l, top: t, right: r, bottom: b) = rect;
    final s = step;
    return Path()
      ..addPolygon([
        Offset(l + 2 * s, t), Offset(r - 2 * s, t), //
        Offset(r - 2 * s, t + s), Offset(r - s, t + s), Offset(r - s, t + 2 * s), Offset(r, t + 2 * s),
        Offset(r, b - 2 * s), Offset(r - s, b - 2 * s), Offset(r - s, b - s), Offset(r - 2 * s, b - s),
        Offset(r - 2 * s, b), Offset(l + 2 * s, b),
        Offset(l + 2 * s, b - s), Offset(l + s, b - s), Offset(l + s, b - 2 * s), Offset(l, b - 2 * s),
        Offset(l, t + 2 * s), Offset(l + s, t + 2 * s), Offset(l + s, t + s), Offset(l + 2 * s, t + s),
      ], true);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(getOuterPath(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  PixelBorder copyWith({BorderSide? side}) => PixelBorder(side: side ?? this.side, step: step);

  @override
  ShapeBorder scale(double t) => PixelBorder(side: side.scale(t), step: step * t);

  @override
  bool operator ==(Object other) => other is PixelBorder && other.side == side && other.step == step;

  @override
  int get hashCode => Object.hash(side, step);
}

/// The colour that floods everything about a code, according to its verdict.
Color riskColor(RiskLevel? risk) => switch (risk) {
      RiskLevel.safe => const Color(0xFFC4F53B),
      RiskLevel.warning => const Color(0xFFFFB81C),
      RiskLevel.dangerous => const Color(0xFFFF4D68),
      null => const Color(0xFFB79CFF),
    };

const violet = Color(0xFF7A4DFF);

ThemeData appTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final paper = isDark ? const Color(0xFF17122B) : const Color(0xFFFFF4DF);
  final text = isDark ? const Color(0xFFFFF4DF) : ink;
  final block = isDark ? const Color(0xFF282044) : Colors.white;
  final line = isDark ? const Color(0xFF5A4E85) : ink;
  final colors = ColorScheme.fromSeed(seedColor: violet, brightness: brightness).copyWith(
    primary: isDark ? const Color(0xFFC4F53B) : ink,
    onPrimary: isDark ? ink : const Color(0xFFFFF4DF),
    surface: paper,
    onSurface: text,
    onSurfaceVariant: isDark ? const Color(0xFFBFB4DD) : const Color(0xFF5C5475),
    surfaceContainerLow: block,
    surfaceContainerHigh: block,
    secondaryContainer: const Color(0xFFC4F53B),
    onSecondaryContainer: ink,
    outline: line,
    outlineVariant: line,
    error: isDark ? const Color(0xFFFF8093) : const Color(0xFFC4123A),
  );
  final base = ThemeData(colorScheme: colors, fontFamily: bodyFont);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: _pixel(56, text),
      titleLarge: _pixel(36, text),
      titleMedium: _pixel(28, text),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: paper,
      foregroundColor: text,
      titleTextStyle: _pixel(38, text),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: block,
      clipBehavior: Clip.antiAlias,
      shape: PixelBorder(side: BorderSide(color: line, width: 2.5)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: _button),
    textButtonTheme: TextButtonThemeData(style: _button),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button.copyWith(
        foregroundColor: WidgetStatePropertyAll(text),
        side: WidgetStatePropertyAll(BorderSide(color: line, width: 2.5)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(PixelBorder()),
        side: WidgetStatePropertyAll(BorderSide(color: line, width: 2.5)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        textStyle: WidgetStatePropertyAll(_label(15)),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: block,
      selectedColor: const Color(0xFFC4F53B),
      shape: PixelBorder(step: 2, side: BorderSide(color: line, width: 2.5)),
      labelStyle: _label(15).copyWith(color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? ink : text)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 74,
      backgroundColor: ink,
      indicatorColor: const Color(0xFFC4F53B),
      indicatorShape: const PixelBorder(),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: states.contains(WidgetState.selected) ? ink : const Color(0xFFFFF4DF)),
      ),
      labelTextStyle: WidgetStatePropertyAll(_label(13).copyWith(color: const Color(0xFFFFF4DF))),
    ),
    dialogTheme: DialogThemeData(
      shape: PixelBorder(step: 5, side: BorderSide(color: line, width: 3)),
      backgroundColor: block,
      titleTextStyle: _pixel(36, text),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: PixelBorder()),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: block,
      border: _PixelInput(line),
      enabledBorder: _PixelInput(line),
      focusedBorder: _PixelInput(violet, width: 3.5),
    ),
  );
}

/// Only for titles.
TextStyle _pixel(double size, Color color) => TextStyle(
      fontFamily: pixelFont,
      fontSize: size,
      height: 1,
      color: color,
    );

TextStyle _label(double size) => TextStyle(
      fontFamily: bodyFont,
      fontSize: size,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
    );

final _button = ButtonStyle(
  shape: const WidgetStatePropertyAll(PixelBorder(step: 4)),
  minimumSize: const WidgetStatePropertyAll(Size(48, 56)),
  textStyle: WidgetStatePropertyAll(_label(17)),
);

/// The same corners around a text field.
class _PixelInput extends OutlineInputBorder {
  _PixelInput(Color color, {double width = 2.5}) : super(borderSide: BorderSide(color: color, width: width));

  PixelBorder get _border => PixelBorder(side: borderSide);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _border.getOuterPath(rect);

  @override
  void paintInterior(Canvas canvas, Rect rect, Paint paint, {TextDirection? textDirection}) =>
      canvas.drawPath(_border.getOuterPath(rect), paint);

  @override
  void paint(Canvas canvas, Rect rect,
          {double? gapStart, double gapExtent = 0, double gapPercentage = 0, TextDirection? textDirection}) =>
      _border.paint(canvas, rect);
}
