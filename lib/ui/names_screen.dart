import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/names/names_data.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

/// The names of Allah as one hadith lists them, whole. It states the count and
/// the repeats and shows the hadith's gradings; it does not choose ninety-nine.
class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key});

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  final _data = loadNames(rootBundle);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<NamesList>(
        future: _data,
        builder: (context, snap) {
          final g = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.namesTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/arch_night_lanterns.webp'
                    : 'assets/images/scenes/courtyard_arch_mosque.webp',
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (g == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.m,
                    Space.page,
                    Space.s,
                  ),
                  child: Text(l.namesIntro(g.count), style: t.bodyMedium),
                ),
                for (final n in g.names) _row(context, n, c, t),
                SectionTitle(l.namesHadithTitle),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l),
                  child: GuideHadithCard(g.hadith),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.l,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    l.namesNote,
                    textAlign: TextAlign.center,
                    style: t.labelMedium!.copyWith(color: c.quiet),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, NameEntry n, AppColors c, TextTheme t) {
    final ar = contentIsArabic(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 3),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.l,
          vertical: Space.s,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text('${n.number}', style: t.labelMedium),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!ar) Text(n.english, style: t.titleSmall),
                  if (!ar && n.meaning.isNotEmpty)
                    Text(n.meaning, style: t.bodySmall),
                ],
              ),
            ),
            Text(
              n.arabic,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppType.quran,
                fontSize: 26,
                color: c.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
