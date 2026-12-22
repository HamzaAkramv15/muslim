import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/prophets/prophets_data.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

/// The prophets, each with the hadith of Bukhari's Book of the Prophets that
/// name them. Sourced and whole; no narrative is written by the app.
class ProphetsScreen extends StatefulWidget {
  const ProphetsScreen({super.key});

  @override
  State<ProphetsScreen> createState() => _ProphetsScreenState();
}

class _ProphetsScreenState extends State<ProphetsScreen> {
  final _data = loadProphets(rootBundle);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<ProphetsData>(
        future: _data,
        builder: (context, snap) {
          final d = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.prophetsTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/desert_ruins_oasis.webp',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.page,
                  Space.m,
                  Space.page,
                  Space.s,
                ),
                child: Text(l.prophetsIntro, style: t.bodyMedium),
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (d == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                for (final p in d.prophets)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.l,
                      vertical: 3,
                    ),
                    child: CreamCard(
                      radius: 16,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProphetScreen(prophet: p),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.l,
                        vertical: Space.m,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ar ? p.nameAr : p.nameEn,
                                  style: t.titleMedium,
                                ),
                                Text(
                                  l.prophetsCount(p.hadith.length),
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (!ar)
                            Text(
                              p.nameAr,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: AppType.quran,
                                fontSize: 26,
                                color: c.primary,
                              ),
                            ),
                          Icon(Icons.chevron_right, color: c.quiet),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.l,
                    Space.page,
                    0,
                  ),
                  child: Text(
                    l.prophetsNote,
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
}

class ProphetScreen extends StatelessWidget {
  const ProphetScreen({super.key, required this.prophet});
  final ProphetEntry prophet;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ar = contentIsArabic(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: ar ? prophet.nameAr : prophet.nameEn,
            back: true,
            image: dark
                ? 'assets/images/scenes/night_arch_crescent.webp'
                : 'assets/images/scenes/desert_ruins_oasis.webp',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.m,
              Space.page,
              Space.s,
            ),
            child: Text(
              l.prophetsCount(prophet.hadith.length),
              style: t.labelMedium,
            ),
          ),
          for (final h in prophet.hadith)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.l,
                vertical: Space.xs,
              ),
              child: GuideHadithCard(h),
            ),
        ],
      ),
    );
  }
}
