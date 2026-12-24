import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/blocklist.dart';
import '../core/phone.dart';
import '../core/settings.dart';
import '../ui/common.dart';
import '../ui/creature.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<Settings>();
    final blocklist = context.watch<Blocklist>();
    final locale = Localizations.localeOf(context).toString();
    final muted = TextStyle(color: context.colors.onSurfaceVariant, height: 1.35);
    final updated = blocklist.updated;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Section(l10n.theme, [
            _Options(
              {for (final t in ThemeMode.values) t: l10n.themeName(t.name)},
              settings.theme,
              (value) => settings.theme = value,
            ),
          ]),
          _Section(l10n.language, [
            _Options(
              {'': l10n.languagePhone, 'es': 'Español', 'en': 'English'},
              settings.locale?.languageCode ?? '',
              (code) => settings.locale = code.isEmpty ? null : Locale(code),
            ),
          ]),
          _Section(l10n.blocklist, [
            Text(
              updated == null
                  ? l10n.blocklistMissing
                  : l10n.blocklistInfo(blocklist.size, DateFormat.MMMMd(locale).add_Hm().format(updated)),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(l10n.blocklistAbout, style: muted),
            if (blocklist.hasFailed)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.blocklistFailed, style: TextStyle(color: context.colors.error)),
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: blocklist.isUpdating ? null : blocklist.update,
              child: Text(blocklist.isUpdating ? l10n.blocklistUpdating : l10n.blocklistUpdate),
            ),
          ]),
          if (defaultTargetPlatform == TargetPlatform.android)
            _Section(l10n.quick, [
              Text(l10n.quickAbout, style: muted),
              const SizedBox(height: 6),
              Text(l10n.quickShare, style: muted),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  if (!await addQuickButton() && context.mounted) context.notify(l10n.quickByHand);
                },
                child: Text(l10n.quickAdd),
              ),
            ]),
          _Section(l10n.about, [
            const Text('QRiatura 2.1.1 · Pablo Climent', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(l10n.credits, style: muted),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationIcon: const Padding(padding: EdgeInsets.all(12), child: CreatureView('QRiatura', null)),
              ),
              child: Text(l10n.licenses),
            ),
          ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Text(title, style: context.text.titleMedium), const SizedBox(height: 10), ...children],
            ),
          ),
        ),
      );
}

class _Options<T> extends StatelessWidget {
  const _Options(this.options, this.selected, this.onChanged);

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        children: [
          for (final MapEntry(:key, :value) in options.entries)
            ChoiceChip(label: Text(value), selected: key == selected, onSelected: (_) => onChanged(key)),
        ],
      );
}
