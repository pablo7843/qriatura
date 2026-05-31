import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:country_flags/country_flags.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../providers/settings_provider.dart';


class LanguageSelectorDialog extends StatelessWidget {
  const LanguageSelectorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<SettingsProvider>();
    final currentLocale = provider.locale;
    final pendingLocale = provider.pendingLocale ?? currentLocale;
    final bool hasChanges = pendingLocale != currentLocale;

    return AlertDialog(
      title: Text(l10n.selectLanguageTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.languageInstructions),
            const SizedBox(height: 20),

            Wrap(
              spacing: 16.0,
              runSpacing: 16.0,
              children: SettingsProvider.supportedLanguageOptions.map((option) {
                final isSelected = pendingLocale == option.locale;

                return GestureDetector(
                  onTap: () {
                    provider.setPendingLocale(option.locale);
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 50,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade300,
                            width: isSelected ? 3.0 : 1.0,
                          ),
                          borderRadius: BorderRadius.circular(8.0),
                          boxShadow: isSelected
                              ? [BoxShadow(color: Theme.of(context).primaryColor.withOpacity(0.5), blurRadius: 4)]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6.0),
                          child: CountryFlag.fromCountryCode(
                            option.flagCode,
                            // ELIMINADO: fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Theme.of(context).primaryColor : null,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            provider.discardPendingLocale();
            Navigator.of(context).pop();
          },
          child: Text(l10n.cancelButton),
        ),
        ElevatedButton(
          onPressed: hasChanges
              ? () {
            provider.savePendingLocale();
            Navigator.of(context).pop();
          }
              : null,
          child: Text(l10n.saveChangesButton),
        ),
      ],
    );
  }
}