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

  static bool matches(Reciter r, String query) {
    final q = fold(query);
    if (q.isEmpty) return true;
    final hay = [fold(r.englishName), fold(r.arabicName ?? ''), fold(r.recitation ?? '')];
    final stripped = q.replaceAll(RegExp(r'^(al|el)'), '');
    return hay.any((h) => h.contains(q) || h.contains(stripped));
  }

  bool _isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final svc = widget.services;
    final list = [for (final r in allReciters) if (matches(r, _q)) r];
    return Scaffold(
      body: ListenableBuilder(
        listenable: svc.settings,
        builder: (context, _) {
          final currentId = svc.settings.value.reciterId ?? reciters.first.id;
          return CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: PageHeader(
                  title: l.reciterSetting,
                  back: true,
                  image: 'assets/images/scenes/courtyard_arch_mosque.webp'),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.s),
                child: TextField(
                  decoration: InputDecoration(
                      hintText: l.reciterSearch,
                      prefixIcon: const Icon(Icons.search)),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                child: Text(l.reciterCount(list.length),
                    style: t.labelMedium),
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
                  trailing: Icon(r.id == currentId ? Icons.check : null,
                      color: c.primary),
                  onTap: () => svc.settings
                      .update(svc.settings.value.copyWith(reciterId: r.id)),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Space.page),
                child: Text(l.reciterSource,
                    textAlign: TextAlign.center, style: t.labelMedium),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: Space.huge)),
          ]);
        },
      ),
    );
  }
}

/// Search rule exposed for tests and reuse.
class ReciterPickerScreenSearch {
  static bool matches(Reciter r, String q) => _ReciterPickerScreenState.matches(r, q);
}
