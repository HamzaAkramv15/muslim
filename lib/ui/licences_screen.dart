import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../l10n/app_localizations.dart';

/// Credits required by the sources' terms (see docs/sources/registry.yaml).
class LicencesScreen extends StatelessWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lines = [
      l.quranTextCredit,
      l.translationsCredit,
      l.audioCredit,
      l.citiesCredit,
      l.fontCredit,
      l.azanCredit,
      l.hadithCredit,
      l.tafsirCredit,
    ];
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageHeader(
            title: l.licencesTitle,
            back: true,
            image: 'assets/images/scenes/village_street.webp',
          ),
          Text(l.licencesIntro),
          const SizedBox(height: 12),
          for (final line in lines)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(line),
              ),
            ),
          const SizedBox(height: 8),
          Chip(label: Text(l.statusUnreviewed)),
          const SizedBox(height: 16),
          Text(l.reportError, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l.reportErrorHint),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () =>
                showLicensePage(context: context, applicationName: l.appTitle),
            child: Text(l.openSourceLicences),
          ),
        ],
      ),
    );
  }
}
