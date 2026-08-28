import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../l10n/ui_text.dart';

/// Compact segmented switcher: EN | हिं | मरा
/// Drop this in an AppBar action, or use [LanguagePickerSheet] as a
/// full-screen picker for the initial "choose your language" welcome step.
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocaleProvider>();
    return PopupMenuButton<AppLanguage>(
      icon: const Icon(Icons.language),
      tooltip: 'Change language',
      initialValue: provider.language,
      onSelected: (lang) => context.read<LocaleProvider>().setLanguage(lang),
      itemBuilder: (context) => AppLanguage.values.map((lang) {
        final selected = lang == provider.language;
        return PopupMenuItem(
          value: lang,
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(lang.displayName),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Full-screen / bottom-sheet language picker for first-run (welcome screen).
class LanguagePickerSheet extends StatelessWidget {
  const LanguagePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const LanguagePickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocaleProvider>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(uiText(context, 'Choose your language'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ...AppLanguage.values.map((lang) {
              final selected = lang == provider.language;
              return Card(
                color: selected
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                child: ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(lang.displayName, style: const TextStyle(fontSize: 18)),
                  trailing: selected ? const Icon(Icons.check_circle) : null,
                  onTap: () {
                    context.read<LocaleProvider>().setLanguage(lang);
                    Navigator.of(context).pop();
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
