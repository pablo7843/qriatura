import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:country_flags/country_flags.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/settings_provider.dart';
import '../../../styles/styles.dart';
import '../../home/presentation/widgets/language_selector_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n     = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsProvider>();
    final isDark   = Theme.of(context).brightness == Brightness.dark;

    final currentLang = SettingsProvider.supportedLanguageOptions.firstWhere(
      (o) => o.locale == settings.locale,
      orElse: () => SettingsProvider.supportedLanguageOptions.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: settings.initialized
          ? ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _sectionHeader(l10n.settingsAppearance,
                    Icons.palette_rounded, context),
                const SizedBox(height: 10),

                _SettingsCard(children: [
                  _SettingsTile(
                    icon: Icons.language_rounded,
                    iconColor: Colors.blueAccent,
                    title: l10n.languageSetting,
                    subtitle: currentLang.name,
                    trailing: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 36, height: 24,
                        child: CountryFlag.fromCountryCode(currentLang.flagCode),
                      ),
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => const LanguageSelectorDialog(),
                    ),
                  ),
                ]),

                const SizedBox(height: 12),

                _SettingsCard(children: [
                  _SettingsTile(
                    icon: isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    iconColor: Colors.orangeAccent,
                    title: l10n.themeSetting,
                    subtitle: _themeLabel(settings.themeMode, l10n),
                    trailing: DropdownButtonHideUnderline(
                      child: DropdownButton<ThemeMode>(
                        value: settings.themeMode,
                        isDense: true,
                        onChanged: (v) {
                          if (v != null) settings.setThemeMode(v);
                        },
                        items: [
                          DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text(l10n.systemTheme)),
                          DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text(l10n.lightTheme)),
                          DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text(l10n.darkTheme)),
                        ],
                      ),
                    ),
                  ),
                ]),

                const SizedBox(height: 24),

                _sectionHeader(l10n.settingsAccessibility,
                    Icons.accessibility_new_rounded, context),
                const SizedBox(height: 10),

                _SettingsCard(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.text_fields_rounded,
                              color: Colors.purple, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.fontSizeSetting,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              Text(
                                  '${(settings.fontSizeFactor * 100).round()}%',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Styles.primaryColor,
                        thumbColor: Styles.primaryColor,
                        overlayColor: Styles.primaryColor.withOpacity(0.15),
                        inactiveTrackColor: Styles.primaryColor.withOpacity(0.2),
                      ),
                      child: Slider(
                        value: settings.fontSizeFactor,
                        min: 0.8, max: 1.2, divisions: 8,
                        label: '${(settings.fontSizeFactor * 100).round()}%',
                        onChanged: settings.setFontSizeFactor,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.settingsFontSmall,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade500)),
                        Text(l10n.settingsFontNormal,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade500)),
                        Text(l10n.settingsFontLarge,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                ]),

                const SizedBox(height: 32),

                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.shield_rounded,
                          color: Styles.primaryColor, size: 32),
                      const SizedBox(height: 6),
                      const Text('QR Shield',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(l10n.settingsVersion,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade400)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _sectionHeader(
      String title, IconData icon, BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Styles.primaryColor),
        const SizedBox(width: 6),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.w800,
            color: Styles.primaryColor, letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  String _themeLabel(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.system: return l10n.systemTheme;
      case ThemeMode.light:  return l10n.lightTheme;
      case ThemeMode.dark:   return l10n.darkTheme;
    }
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
