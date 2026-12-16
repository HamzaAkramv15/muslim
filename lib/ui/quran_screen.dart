import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'full_quran_screen.dart';
import 'khatm_screen.dart';
import 'reader_screen.dart';
import 'search_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  bool _juz = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final svc = widget.services;
    final nf = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: l.navQuran,
          image: 'assets/images/scenes/watercolor_courtyard.webp',
          actions: [
            IconButton(
              tooltip: l.searchTitle,
              icon: const Icon(Icons.search),
              onPressed: () => openSearch(context, svc),
            ),
          ],
        ),
        if (svc.settings.value.stop case (final ss, final sa))
          HairlineRow(
            leading: Icon(Icons.front_hand, color: c.accentText),
            title: l.stopMarkRowTitle,
            subtitle: l.stopMarkRowSub(
              verseRef(context, svc.surahs[ss - 1], sa),
            ),
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    ReaderScreen(services: svc, surah: ss, initialAyah: sa),
              ),
            ),
          ),
        HairlineRow(
          leading: Icon(Icons.auto_stories_outlined, color: c.primary),
          title: l.fullQuranTitle,
          subtitle: svc.settings.value.lastRead == null
              ? l.fullQuranHint
              : l.fullQuranContinue,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => FullQuranScreen(services: svc)),
          ),
        ),
        HairlineRow(
          leading: Icon(Icons.event_repeat_outlined, color: c.primary),
          title: l.khatmTitle,
          subtitle: l.khatmHint,
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => KhatmScreen(services: svc))),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            Space.xs,
            Space.page,
            Space.s,
          ),
          child: Row(
            children: [
              _tab(l.tabSurahs, !_juz, () => setState(() => _juz = false)),
              const SizedBox(width: Space.s),
              _tab(l.tabJuz, _juz, () => setState(() => _juz = true)),
            ],
          ),
        ),
        Expanded(
          child: _juz
              ? ListView.builder(
                  itemCount: svc.juzs.length,
                  itemBuilder: (_, i) {
                    final j = svc.juzs[i];
                    final s = svc.surahs[j.surah - 1];
                    return cascade(
                      i,
                      HairlineRow(
                        leading: StarBadge(nf.format(j.number)),
                        title: l.juzLabel(j.number),
                        subtitle: l.juzStarts(s.transliteration, j.ayah),
                        trailing: Text(
                          s.arabicName,
                          style: TextStyle(
                            fontFamily: AppType.quran,
                            fontSize: 24,
                            color: c.primary,
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              services: svc,
                              surah: j.surah,
                              initialAyah: j.ayah,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                )
              : ListView.builder(
                  itemCount: svc.surahs.length,
                  itemBuilder: (_, i) {
                    final s = svc.surahs[i];
                    return cascade(
                      i,
                      HairlineRow(
                        leading: StarBadge(nf.format(s.number)),
                        title: s.transliteration,
                        subtitle: contentIsArabic(context)
                            ? '${l.ayatCount(s.ayat)}، ${s.meccan ? l.meccan : l.medinan}'
                            : '${s.englishName}, ${l.ayatCount(s.ayat)}, ${s.meccan ? l.meccan : l.medinan}',
                        trailing: Text(
                          s.arabicName,
                          style: TextStyle(
                            fontFamily: AppType.quran,
                            fontSize: 26,
                            color: c.primary,
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ReaderScreen(services: svc, surah: s.number),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    final c = context.colors;
    return Material(
      color: selected ? c.primary : c.mist,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.xl,
            vertical: Space.s + 2,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              fontSize: 14,
              color: selected ? c.onPrimary : c.primary,
            ),
          ),
        ),
      ),
    );
  }
}
