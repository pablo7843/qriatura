import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/analysis.dart';
import '../l10n/app_localizations.dart';
import 'creature.dart';
import 'theme.dart';

extension Context on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// With big letters, what goes side by side has to go one below the other.
  bool get hasBigText => MediaQuery.textScalerOf(this).scale(10) > 14;

  void notify(String message, {SnackBarAction? action}) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action, persist: false));

  void copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    notify(l10n.copied);
  }

  /// Asks before doing something that has no way back.
  Future<bool> confirm(String title, String body, String action) async =>
      await showDialog<bool>(
        context: this,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: context.colors.error),
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
            FilledButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)),
          ],
        ),
      ) ??
      false;
}

/// The mark of each verdict, so that it never depends only on the colour.
IconData? riskIcon(RiskLevel? risk) => switch (risk) {
      RiskLevel.safe => Icons.check_sharp,
      RiskLevel.warning => Icons.priority_high_sharp,
      RiskLevel.dangerous => Icons.close_sharp,
      null => null,
    };

/// A box with a thick outline and a hard shadow, like a sticker.
class Sticker extends StatelessWidget {
  const Sticker({super.key, required this.child, this.color = Colors.white, this.shadow = 5, this.step = 4});

  final Widget child;
  final Color color;
  final double shadow;
  final double step;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(right: shadow, bottom: shadow),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: PixelBorder(step: step),
            shadows: [BoxShadow(color: ink, offset: Offset(shadow, shadow))],
          ),
          child: Material(
            color: color,
            clipBehavior: Clip.antiAlias,
            shape: PixelBorder(step: step, side: const BorderSide(color: ink, width: 3)),
            child: child,
          ),
        ),
      );
}

class StickerButton extends StatelessWidget {
  const StickerButton(this.icon, this.label, this.onPressed, {super.key, this.color = Colors.white});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: Sticker(
          color: color,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  Icon(icon, color: ink, size: 22),
                  Flexible(
                    child: Text(label, style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// What a screen shows when there is nothing to show.
class EmptyState extends StatelessWidget {
  const EmptyState(this.title, {super.key, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CreatureView(title, null, size: 120, isAlive: true),
              const SizedBox(height: 20),
              Text(title, textAlign: TextAlign.center, style: context.text.titleMedium),
              if (body case final body?) ...[
                const SizedBox(height: 8),
                Text(body, textAlign: TextAlign.center, style: TextStyle(color: context.colors.onSurfaceVariant)),
              ],
            ],
          ),
        ),
      );
}
