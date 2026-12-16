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
    final stop = svc.settings.value.stop;
    final lastRead = svc.settings.value.lastRead;
    // Everything scrolls together: the header, the reading shortcuts and the
    // tabs move away with the list, so the whole screen is for the surahs.
    final head = <Widget>[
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
      if (stop case (final ss, final sa))
        HairlineRow(
          leading: Icon(Icons.front_hand, color: c.accentText),
          title: l.stopMarkRowTitle,
          subtitle: l.stopMarkRowSub(verseRef(context, svc.surahs[ss - 1], sa)),
          trailing: Icon(Icons.chevron_right, color: c.quiet),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  ReaderScreen(services: svc, surah: ss, initialAyah: sa),
            ),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 0),
        child: Row(
          children: [
            Expanded(
              child: _shortcut(
                Icons.auto_stories_outlined,
                l.fullQuranTitle,
                lastRead == null ? null : l.fullQuranContinue,
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FullQuranScreen(services: svc),
                  ),
                ),
              ),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: _shortcut(
                Icons.event_repeat_outlined,
                l.khatmTitle,
                null,
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => KhatmScreen(services: svc)),
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.page,
          Space.m,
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
    ];
    final count = _juz ? svc.juzs.length : svc.surahs.length;
    return ListView.builder(
      itemCount: head.length + count,
      itemBuilder: (context, i) {
        if (i < head.length) return head[i];
        final k = i - head.length;
        if (_juz) {
          final j = svc.juzs[k];
          final s = svc.surahs[j.surah - 1];
          return cascade(
            k,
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
        }
        final s = svc.surahs[k];
        return cascade(
          k,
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
                builder: (_) => ReaderScreen(services: svc, surah: s.number),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _shortcut(
    IconData icon,
    String title,
    String? sub,
    VoidCallback onTap,
  ) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return CreamCard(
      onTap: onTap,
      radius: 16,
      padding: const EdgeInsets.all(Space.m),
      child: Row(
        children: [
          Icon(icon, color: c.primary),
          const SizedBox(width: Space.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (sub != null)
                  Text(
                    sub,
                    style: t.labelSmall!.copyWith(color: c.quiet),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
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
