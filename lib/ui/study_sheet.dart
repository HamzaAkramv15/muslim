import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/paper.dart';
import '../core/design/theme.dart';
import '../features/quran/quran_importer.dart';
import '../features/quran/surah_info.dart';
import '../features/quran/translation_importer.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// Study a verse: the Arabic in large type, where it sits, and every bundled
/// translation side by side, each with its translator. Nothing is merged.
Future<void> showStudy(BuildContext context, AppServices services, Ayah a) {
  return showAppSheet<void>(
    context,
    builder: (ctx) => _StudyBody(services: services, ayah: a),
  );
}

class _StudyBody extends StatelessWidget {
  const _StudyBody({required this.services, required this.ayah});
  final AppServices services;
  final Ayah ayah;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final type = AppType(Localizations.localeOf(context).languageCode);
    final surah = services.surahs[ayah.surah - 1];
    final parts = splitBasmala(ayah, services.basmala);
    final juz = juzOf(services.juzs, ayah.surah, ayah.ayah);
    return FutureBuilder<List<Translation>>(
      future: Future.wait([for (final id in bundledTranslationIds) services.translation(id)]),
      builder: (context, snap) {
        final translations = snap.data ?? const <Translation>[];
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.huge),
          children: [
            Text('${isolate(surah.transliteration)} ${ayah.surah}:${ayah.ayah}',
                style: type.editorialTitle(c, size: 28)),
            const SizedBox(height: Space.xs),
            Text(l.studyPosition(ayah.ayah, surah.ayat, l.juzLabel(juz)),
                style: type.metadata(c)),
            const SizedBox(height: Space.xl),
            Text(parts.rest,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: type.quranText(c, 1.15)),
            const SizedBox(height: Space.xl),
            Text(l.studyTranslations, style: type.margin(c)),
            const SizedBox(height: Space.m),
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
                        child: Text(t.verses['${ayah.surah}:${ayah.ayah}']!,
                            style: type.reading(c, lang: t.meta.id.split('.').first)),
                      ),
                      const SizedBox(height: Space.s),
                      Text(
                          t.meta.name.trim() == t.meta.translator.trim()
                              ? l.translationLabel(isolate(t.meta.name.trim()))
                              : l.translatorBy(isolate(t.meta.name.trim()),
                                  isolate(t.meta.translator.trim())),
                          style: type.margin(c)),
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
