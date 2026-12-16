import '../features/audio/sound_preview.dart';

import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/audio/reciters.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// Searchable list of every reciter in the catalogue (verse-by-verse sets
/// first, then the mp3quran.net surah recitations). Matches Latin or Arabic
/// names.
class ReciterPickerScreen extends StatefulWidget {
  const ReciterPickerScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<ReciterPickerScreen> createState() => _ReciterPickerScreenState();
}

class _ReciterPickerScreenState extends State<ReciterPickerScreen> {
  String _q = '';

  /// Lower-case, strips spaces/hyphens and Arabic diacritics so "el minshawi",
  /// "Al-Minshawi" and "منشاوي" all find the same reciter.
  static String fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[ً-ٰٟ]'), '')
      .replaceAll(RegExp(r"[\s\-'’`.]"), '')
      .replaceAll(RegExp(r'^(al|el)'), '');

  /// Spellings people actually type for names that have several in English.
  static const _aliases = {
    'okely': 'muaiqly',
    'okaily': 'muaiqly',
    'oqayli': 'muaiqly',
    'moaiqly': 'muaiqly',
    'mueaqly': 'muaiqly',
    'sudays': 'sudais',
    'sudeis': 'sudais',
    'shuraim': 'shuraym',
    'shureim': 'shuraym',
    'afasy': 'alafasy',
    'afasi': 'alafasy',
    'abdelbasit': 'abdulbasit',
    'abdelbaset': 'abdulbasit',
    'hosary': 'husary',
    'hussary': 'husary',
    'huzaifi': 'hudhaify',
    'huthaify': 'hudhaify',
  };

  /// Consonant skeleton: "Refat", "Rifat" and "Refaat" all become "rft";
  /// "Minshawi", "Menshawi" and "Manshawy" become "mnshw". Used when plain
  /// matching finds nothing, so spelling variants still find the reciter.
  static String skeleton(String s) => s
      .toLowerCase()
      .replaceAll('ph', 'f')
      .replaceAll('q', 'k')
      .replaceAll(RegExp(r'[^a-z]'), '')
      .replaceAll(RegExp(r'[aeiouy]'), '')
      .replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);

  static bool matches(Reciter r, String query) {
    var q = fold(query);
    if (q.isEmpty) return true;
    q = _aliases[q] ?? q;
    final hay = [
      fold(r.englishName),
      fold(r.arabicName ?? ''),
      fold(r.recitation ?? ''),
    ];
    final stripped = q.replaceAll(RegExp(r'^(al|el)'), '');
    if (hay.any((h) => h.contains(q) || h.contains(stripped))) return true;
    final sk = skeleton(stripped);
    return sk.length >= 3 && skeleton(r.englishName).contains(sk);
  }

  bool _isAr(BuildContext c) => contentIsArabic(c);

  @override
  void dispose() {
    soundPreview.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final svc = widget.services;
    final list = [
      for (final r in allReciters)
        if (matches(r, _q)) r,
    ];
    return Scaffold(
      body: ListenableBuilder(
        listenable: svc.settings,
        builder: (context, _) {
          final currentId = svc.settings.value.reciterId ?? reciters.first.id;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PageHeader(
                  title: l.reciterSetting,
                  back: true,
                  image: 'assets/images/scenes/courtyard_arch_mosque.webp',
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.l,
                    0,
                    Space.l,
                    Space.s,
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: l.reciterSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => _q = v),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.page),
                  child: Text(
                    l.reciterCount(list.length),
                    style: t.labelMedium,
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final r = list[i];
                  final partial = r.surahs;
                  final sub = [
                    if (r.arabicName != null && !_isAr(context)) r.arabicName!,
                    if (r.arabicName != null && _isAr(context)) r.englishName,
                    if (r.recitation != null) r.recitation!,
                    if (partial != null) l.reciterPartial(partial.length),
                  ].where((e) => e.isNotEmpty).join('  ·  ');
                  return HairlineRow(
                    title: reciterLabel(context, r.englishName, r.arabicName),
                    subtitle: sub.isEmpty ? null : sub,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (soundPreview.supported)
                          ListenableBuilder(
                            listenable: soundPreview,
                            builder: (context, _) {
                              final on =
                                  soundPreview.playingKey == 'reciter_${r.id}';
                              return IconButton(
                                tooltip: l.reciterHear,
                                icon: Icon(
                                  on
                                      ? Icons.stop_circle_outlined
                                      : Icons.play_circle_outline,
                                  color: c.primary,
                                ),
                                onPressed: () => soundPreview.playUrl(
                                  'reciter_${r.id}',
                                  reciterSampleUrl(r),
                                ),
                              );
                            },
                          ),
                        SizedBox(
                          width: 24,
                          child: Icon(
                            r.id == currentId ? Icons.check : null,
                            color: c.primary,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => svc.settings.update(
                      svc.settings.value.copyWith(reciterId: r.id),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(
                    l.reciterSource,
                    textAlign: TextAlign.center,
                    style: t.labelMedium,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: Space.huge)),
            ],
          );
        },
      ),
    );
  }
}

/// Search rule exposed for tests and reuse.
class ReciterPickerScreenSearch {
  static bool matches(Reciter r, String q) =>
      _ReciterPickerScreenState.matches(r, q);
}

/// The chosen reciter has no recording of [surah]: say so and offer working
/// alternatives (the same reciter's other recordings first). The pick is for
/// the current reading only; the caller must NOT save it as the default.
Future<Reciter?> askAlternativeReciter(
  BuildContext context,
  Reciter from,
  int surah,
) {
  final l = AppLocalizations.of(context);
  final options = alternativesFor(from, surah);
  return showModalBottomSheet<Reciter>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.l),
        children: [
          Text(l.audioNoSurah, style: Theme.of(ctx).textTheme.bodyMedium),
          const SizedBox(height: Space.m),
          Text(l.audioTryInstead, style: Theme.of(ctx).textTheme.titleSmall),
          const SizedBox(height: Space.s),
          Text(
            l.audioTryInsteadNote,
            style: Theme.of(ctx).textTheme.labelMedium,
          ),
          const SizedBox(height: Space.s),
          for (final r in options)
            HairlineRow(
              title: reciterLabel(ctx, r.englishName, r.arabicName),
              subtitle: r.recitation,
              trailing: Icon(
                r.followsAyah ? Icons.format_list_numbered : Icons.play_arrow,
              ),
              onTap: () => Navigator.of(ctx).pop(r),
            ),
        ],
      ),
    ),
  );
}
