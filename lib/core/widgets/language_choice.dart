import 'package:flutter/material.dart';

import '../l10n/locale_controller.dart';
import '../theme/app_theme.dart';

/// The two languages as a list of tappable rows. Used on the first-launch screen and in Profile.
class LanguageOptions extends StatelessWidget {
  final Locale selected;
  final ValueChanged<Locale> onSelected;

  const LanguageOptions({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    // Each language is named in itself, so it can be found whichever one is showing.
    const options = [
      (LocaleController.swahili, 'Kiswahili'),
      (LocaleController.english, 'English'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options)
          ListTile(
            minVerticalPadding: 14,
            title: Text(option.$2, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            trailing: selected.languageCode == option.$1.languageCode
                ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.secondary)
                : const Icon(Icons.circle_outlined),
            onTap: () => onSelected(option.$1),
          ),
      ],
    );
  }
}

/// Shown once, before anything else, until a language is chosen. Written in both languages.
class LanguageChoiceScreen extends StatefulWidget {
  final LocaleController controller;

  const LanguageChoiceScreen({super.key, required this.controller});

  @override
  State<LanguageChoiceScreen> createState() => _LanguageChoiceScreenState();
}

class _LanguageChoiceScreenState extends State<LanguageChoiceScreen> {
  Locale _selected = LocaleController.swahili;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Center(
                child: Icon(Icons.translate_rounded, size: 56, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 20),
              Text(
                'Chagua lugha',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Choose your language',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Card(
                child: LanguageOptions(
                  selected: _selected,
                  onSelected: (locale) => setState(() => _selected = locale),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => widget.controller.set(_selected),
                child: Text(_selected.languageCode == 'sw' ? 'Endelea' : 'Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
