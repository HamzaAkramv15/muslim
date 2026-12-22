import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/wudu/wudu_steps.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'prayer_guide_screen.dart' show GuideHadithCard;

/// Wudu one step at a time: a picture, what to do, how many times (only when
/// the hadith says), and the hadith itself. Nothing here is a ruling.
class WuduStepsScreen extends StatefulWidget {
  const WuduStepsScreen({super.key, this.initialStep = 0});
  final int initialStep;

  @override
  State<WuduStepsScreen> createState() => _WuduStepsScreenState();
}

class _WuduStepsScreenState extends State<WuduStepsScreen> {
  final _data = loadWuduGuide(rootBundle);
  late int _i = widget.initialStep;

  // The pictures are cream drawings: they sit on a cream plate in both themes.
  static const _plate = Color(0xFFEEE8D6);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ar = contentIsArabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: FutureBuilder<WuduGuide>(
        future: _data,
        builder: (context, snap) {
          final guide = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.huge),
            children: [
              PageHeader(
                title: l.wuduStepsTitle,
                back: true,
                image: dark
                    ? 'assets/images/scenes/night_arch_crescent.webp'
                    : 'assets/images/scenes/arch_sunset_plaza.webp',
              ),
              if (snap.hasError)
                Padding(
                  padding: const EdgeInsets.all(Space.page),
                  child: Text(l.dataError, style: t.bodyMedium),
                )
              else if (guide == null)
                const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                ..._body(context, l, c, t, ar, guide),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    TextTheme t,
    bool ar,
    WuduGuide guide,
  ) {
    final steps = guide.steps;
    final s = steps[_i];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.m, Space.page, 0),
        child: Semantics(
          label: l.wuduStepOf(_i + 1, steps.length),
          child: LinearProgressIndicator(
            value: (_i + 1) / steps.length,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
            color: c.accent,
            backgroundColor: c.line,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, 0),
        child: Text(
          l.wuduStepOf(_i + 1, steps.length),
          style: t.labelMedium!.copyWith(color: c.quiet),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, 0),
        child: CreamCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: ColoredBox(
                  color: _plate,
                  child: AspectRatio(
                    aspectRatio: 487 / 270,
                    child: Image.asset(
                      s.image,
                      fit: BoxFit.cover,
                      semanticLabel: ar ? s.titleAr : s.titleEn,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Space.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? s.titleAr : s.titleEn, style: t.headlineSmall),
                    const SizedBox(height: Space.xs),
                    Text(ar ? s.bodyAr : s.bodyEn, style: t.bodyMedium),
                    if (s.count != null || s.inVerse) ...[
                      const SizedBox(height: Space.s),
                      Wrap(
                        spacing: Space.s,
                        children: [
                          if (s.inVerse) Chip(label: Text(l.wuduInQuran)),
                          if (s.count != null)
                            Chip(label: Text(l.wuduTimes(s.count!))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _i == 0 ? null : () => setState(() => _i--),
                child: Text(l.wuduPrevious),
              ),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: FilledButton(
                onPressed: _i == steps.length - 1
                    ? null
                    : () => setState(() => _i++),
                child: Text(l.wuduNext),
              ),
            ),
          ],
        ),
      ),
      if (s.inVerse) ...[
        SectionTitle(l.wuduVerseTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: CreamCard(
            padding: const EdgeInsets.all(Space.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  guide.verse.arabic,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppType.quran,
                    fontSize: 22,
                    height: 1.9,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: Space.s),
                Text(guide.verse.english, style: t.bodyMedium),
                const SizedBox(height: Space.xs),
                Text(l.wuduVerseCredit, style: t.labelMedium),
              ],
            ),
          ),
        ),
      ],
      SectionTitle(l.wuduHadithTitle),
      for (final h in s.hadith)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.l,
            vertical: Space.xs,
          ),
          child: GuideHadithCard(h),
        ),
      SectionTitle(l.wuduIntentionTitle),
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.l,
          vertical: Space.xs,
        ),
        child: GuideHadithCard(guide.intention),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, 0),
        child: Text(l.wuduIntentionNote, style: t.labelMedium),
      ),
      SectionTitle(l.wuduOverview),
      SizedBox(
        height: 64,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          itemCount: steps.length,
          separatorBuilder: (_, _) => const SizedBox(width: Space.s),
          itemBuilder: (context, k) {
            final on = k == _i;
            return Semantics(
              button: true,
              selected: on,
              label: ar ? steps[k].titleAr : steps[k].titleEn,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _i = k),
                child: Container(
                  width: 56,
                  decoration: BoxDecoration(
                    color: on ? c.primary : c.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: on ? c.primary : c.line),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${k + 1}',
                    style: t.titleMedium!.copyWith(
                      color: on ? c.onPrimary : c.ink,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.page, Space.l, Space.page, 0),
        child: Text(
          l.wuduNote,
          textAlign: TextAlign.center,
          style: t.labelMedium!.copyWith(color: c.quiet),
        ),
      ),
    ];
  }
}
