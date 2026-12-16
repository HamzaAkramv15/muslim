import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/paper.dart';
import '../core/design/theme.dart';
import '../features/quran/quran_importer.dart';
import '../features/quran/surah_info.dart';
import '../features/quran/translation_importer.dart';
import '../features/tafsir/tafsir_store.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// A verse opened for understanding: the Arabic and where it sits, then two
/// tabs. "Explanation" shows a tafsir (the reader picks the book) and
/// "Translations" shows every bundled translation side by side with its
/// translator. Nothing is merged or paraphrased by the app.
Future<void> showStudy(BuildContext context, AppServices services, Ayah a) {
  return showAppSheet<void>(
    context,
    builder: (ctx) => _StudyBody(services: services, ayah: a),
  );
}

class _StudyBody extends StatefulWidget {
  const _StudyBody({required this.services, required this.ayah});
  final AppServices services;
  final Ayah ayah;

  @override
  State<_StudyBody> createState() => _StudyBodyState();
}

class _StudyBodyState extends State<_StudyBody> {
  /// Translations arrive one at a time (each is parsed in the background), so
  /// opening the sheet never starts ten parses at once and the first ones show
  /// as soon as they are ready.
  late final Stream<List<Translation>> _translationStream = () async* {
    final got = <Translation>[];
    for (final id in bundledTranslationIds) {
      got.add(await widget.services.translation(id));
      yield List.of(got);
    }
  }();

  late final TafsirStore _store = TafsirStore(
    client: tafsirClientFactory(),
    cacheDir: widget.services.downloader == null
        ? null
        : Directory('${widget.services.downloader!.root.parent.path}/tafsir'),
  );
  TafsirEdition? _edition;
  Future<String?>? _text;

  void _pick(TafsirEdition e) {
    setState(() {
      _edition = e;
      _text = _store.load(e, widget.ayah.surah, widget.ayah.ayah);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    // Explanation books follow the language chosen for the Quran, prayers and
    // names, not the menu language.
    final lang = ContentLanguage.of(context);
    final type = AppType(lang);
    final surah = widget.services.surahs[widget.ayah.surah - 1];
    final parts = splitBasmala(widget.ayah, widget.services.basmala);
    final juz = juzOf(
      widget.services.juzs,
      widget.ayah.surah,
      widget.ayah.ayah,
    );
    if (_edition == null) {
      // First build only: choose the default book for the app language.
      _edition = editionsFor(lang).first;
      _text = _store.load(_edition!, widget.ayah.surah, widget.ayah.ayah);
    }
    final height = MediaQuery.sizeOf(context).height * 0.86;
    return SizedBox(
      height: height,
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.s,
                Space.page,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    verseRef(context, surah, widget.ayah.ayah),
                    style: type.editorialTitle(c, size: 26),
                  ),
                  Text(
                    l.studyPosition(
                      widget.ayah.ayah,
                      surah.ayat,
                      l.juzLabel(juz),
                    ),
                    style: type.metadata(c),
                  ),
                  const SizedBox(height: Space.m),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: SingleChildScrollView(
                      child: Text(
                        parts.rest,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: type.quranText(c, 1.0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.s),
            TabBar(
              labelColor: c.primary,
              unselectedLabelColor: c.quiet,
              indicatorColor: c.accent,
              tabs: [
                Tab(text: l.studyTabExplanation),
                Tab(text: l.studyTabTranslations),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _explanation(context, l, c, type, lang),
                  _translations(context, l, c, type),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _explanation(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
    String lang,
  ) {
    final e = _edition!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Space.page,
        Space.m,
        Space.page,
        Space.huge,
      ),
      children: [
        Text(l.tafsirBooks, style: type.margin(c)),
        const SizedBox(height: Space.s),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final b in editionsFor(lang))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: Space.s),
                  child: ChoiceChip(
                    label: Text(lang == 'ar' ? b.nameAr : b.name),
                    selected: b.slug == e.slug,
                    onSelected: (_) => _pick(b),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.l),
        FutureBuilder<String?>(
          key: ValueKey(e.slug),
          future: _text,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(Space.xl),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snap.hasError) {
              return Text(
                l.tafsirLoadFailed,
                style: type.body(c).copyWith(color: c.error),
              );
            }
            final text = snap.data;
            if (text == null) return Text(l.tafsirNone, style: type.body(c));
            final arabic = e.lang == 'ar';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directionality(
                  textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                  child: SelectableText(
                    text,
                    style: arabic
                        ? TextStyle(
                            fontFamily: AppType.arabicDisplay,
                            fontSize: 22,
                            height: 2.0,
                            color: c.ink,
                          )
                        : type.reading(c, lang: 'en'),
                  ),
                ),
                const SizedBox(height: Space.l),
                Text(
                  l.tafsirSource(
                    isolate(lang == 'ar' ? e.nameAr : e.name),
                    isolate(e.author),
                  ),
                  style: type.margin(c),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _translations(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
  ) {
    final ayah = widget.ayah;
    return StreamBuilder<List<Translation>>(
      stream: _translationStream,
      builder: (context, snap) {
        final translations = snap.data ?? const <Translation>[];
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            Space.m,
            Space.page,
            Space.huge,
          ),
          children: [
            for (final t in translations)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.m),
                child: InsetSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: isRtlLanguage(t.meta.id.split('.').first)
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: Text(
                          t.verses['${ayah.surah}:${ayah.ayah}']!,
                          style: type.reading(
                            c,
                            lang: t.meta.id.split('.').first,
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.s),
                      Text(
                        t.meta.name.trim() == t.meta.translator.trim()
                            ? l.translationLabel(isolate(t.meta.name.trim()))
                            : l.translatorBy(
                                isolate(t.meta.name.trim()),
                                isolate(t.meta.translator.trim()),
                              ),
                        style: type.margin(c),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
