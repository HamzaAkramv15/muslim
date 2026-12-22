import 'dart:async';
import 'dart:ui' as ui;

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app_services.dart';
import '../core/design/components.dart' show motion;
import '../core/design/theme.dart';
import '../core/time/timezones.dart';
import '../features/discovery/daily_verse.dart';
import '../features/prayer/schedule_service.dart';
import '../l10n/app_localizations.dart';
import 'jumuah_screen.dart';
import 'labels.dart';
import 'location_picker.dart';
import 'method_picker.dart';
import 'prayer_widgets.dart';
import 'reader_screen.dart';
import 'search_screen.dart';
import '../core/design/season_scope.dart';
import '../features/calendar/hijri_date.dart';
import '../features/calendar/season.dart';
import 'dhikr_day_card.dart';
import 'khatm_screen.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';

/// Home is a personal front page, not a dashboard: a quiet greeting, the day
/// drawn to scale, a ribbon for where you stopped, one editorial spread for
/// the day's verse, and a typographic index of subjects.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.services,
    required this.onOpenTab,
  });
  final AppServices services;
  final void Function(int) onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && TickerMode.of(context)) setState(() {});
    });
    widget.services.settings.addListener(_changed);
  }

  /// Tabs stay alive behind each other. A hidden tab ignores changes (reading
  /// position, alerts, ...) and redraws when it is shown again, so scrolling
  /// the Quran never redraws Home and Prayer in the background.
  void _changed() {
    if (mounted && TickerMode.of(context)) setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    widget.services.settings.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TickerMode.of(context); // shown again => redraw with the latest values
    final l = AppLocalizations.of(context);
    final svc = widget.services;
    final s = svc.settings.value;
    final locale = Localizations.localeOf(context);
    final nowUtc = svc.now().toUtc();
    final c = context.colors;
    final season = SeasonScope.of(context);
    final type = AppType(locale.languageCode);

    final loc = s.place == null ? null : locationFor(s.place!.timeZone);
    final localNow = loc == null
        ? nowUtc.toLocal()
        : tz.TZDateTime.from(nowUtc, loc);

    Widget card;
    if (s.place == null) {
      card = SetupPanel(
        title: l.chooseLocation,
        body: l.chooseLocationHint,
        onTap: () => pickLocation(context, svc),
      );
    } else if (s.method == null) {
      card = SetupPanel(
        title: l.chooseMethod,
        body: l.chooseMethodHint,
        onTap: () => pickMethod(context, svc),
      );
    } else {
      final next = nextPrayer(
        place: s.place!,
        method: s.method!,
        nowUtc: nowUtc,
        asr: s.asr,
        isRamadan: isRamadanOn(localNow),
      );
      final today = scheduleFor(
        place: s.place!,
        year: localNow.year,
        month: localNow.month,
        day: localNow.day,
        method: s.method!,
        asr: s.asr,
        isRamadan: isRamadanOn(localNow),
      );
      card = _nextCard(
        context,
        l,
        c,
        type,
        next,
        today,
        nowUtc,
        '${s.place!.name}, ${l.methodLabel(methodName(l, s.method!.id))}',
      );
    }

    final top = MediaQuery.paddingOf(context).top;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.huge),
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SceneHeader(
              image:
                  season.scene ??
                  (Theme.of(context).brightness == Brightness.dark
                      ? 'assets/images/scenes/night_arch_crescent.webp'
                      : 'assets/images/scenes/arch_sunset_plaza.webp'),
              height: 330 + top,
              scrim: season == Season.none ? 0 : 0.34,
              alignment: season == Season.none
                  ? const Alignment(0, -0.3)
                  : const Alignment(0, 0.1),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  Space.page,
                  top + Space.s,
                  Space.s,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: l.searchTitle,
                          icon: const Icon(Icons.search),
                          style: _glass(c),
                          onPressed: () => openSearch(context, svc),
                        ),
                        IconButton(
                          tooltip: l.settingsTitle,
                          icon: const Icon(Icons.tune),
                          style: _glass(c),
                          onPressed: () => openSettings(context, svc),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (season != Season.none)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              switch (season) {
                                Season.ramadan => l.seasonRamadan,
                                Season.hajj => l.seasonHajj,
                                _ => l.seasonEid,
                              },
                              style: type.arabic
                                  ? TextStyle(
                                      fontFamily: AppType.arabicDisplay,
                                      fontSize: 42,
                                      height: 1.4,
                                      color: const Color(0xFFF7F0DF),
                                    )
                                  : type.editorialTitle(
                                      c,
                                      size: season == Season.hajj ? 30 : 38,
                                      color: const Color(0xFFF7F0DF),
                                    ),
                            ),
                          ),
                          // A small lantern and crescent, Ramadan only.
                          if (season == Season.ramadan) ...[
                            const SizedBox(width: Space.m),
                            const RamadanMark(height: 34),
                          ],
                        ],
                      )
                    else ...[
                      Text(
                        'السلام عليكم',
                        style: TextStyle(
                          fontFamily: AppType.arabicDisplay,
                          fontSize: 40,
                          height: 1.4,
                          color: c.ink,
                        ),
                      ),
                      if (!type.arabic)
                        Text(l.greetingPeace, style: type.editorialDeck(c)),
                    ],
                    const SizedBox(height: Space.xs),
                    Text(
                      latinDigits(
                        DateFormat.yMMMMEEEEd(locale.toString())
                            .format(localNow),
                      ),
                      style: type.metadata(c),
                    ),
                    Builder(
                      builder: (_) {
                        final hd = hijriFor(localNow);
                        if (hd == null) return const SizedBox.shrink();
                        return Text(
                          '${latinDigits(hijriLabel(hd, locale.languageCode))}, ${l.hijriCalculated}',
                          style: type.metadata(c),
                        );
                      },
                    ),
                    const SizedBox(height: Space.xxl),
                  ],
                ),
              ),
            ),
          ],
        ),
        Transform.translate(
          offset: const Offset(0, -Space.xl),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: Reveal(
              delay: const Duration(milliseconds: 180),
              child: card,
            ),
          ),
        ),
        Reveal(
          delay: const Duration(milliseconds: 280),
          child: JumuahCard(
            services: widget.services,
            today: DateTime(localNow.year, localNow.month, localNow.day),
          ),
        ),
        Reveal(
          delay: const Duration(milliseconds: 320),
          child: _discovery(context, l, c, type, localNow),
        ),
        const SizedBox(height: Space.xl),
        Reveal(
          delay: const Duration(milliseconds: 440),
          child: _continue(context, l, c, type),
        ),
        const SizedBox(height: Space.m),
        Reveal(
          delay: const Duration(milliseconds: 500),
          child: DhikrDayCard(
            services: widget.services,
            today: DateTime(localNow.year, localNow.month, localNow.day),
          ),
        ),
        const SizedBox(height: Space.xl),
        Reveal(
          delay: const Duration(milliseconds: 540),
          child: _index(context, l, c, type),
        ),
      ],
    );
  }

  ButtonStyle _glass(AppColors c) => IconButton.styleFrom(
    backgroundColor: c.background.withValues(alpha: 0.6),
    foregroundColor: c.ink,
  );

  /// Next prayer plus today's five times, as one card.
  Widget _nextCard(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
    ScheduleEntry next,
    DaySchedule today,
    DateTime nowUtc,
    String basis,
  ) {
    final remaining = next.utc.difference(nowUtc);
    final h = remaining.inHours, m = remaining.inMinutes % 60;
    final five = [
      for (final p in obligatory)
        today.entries.where((e) => e.prayer == p).firstOrNull,
    ].whereType<ScheduleEntry>().toList();
    return CreamCard(
      padding: EdgeInsets.zero,
      onTap: () => widget.onOpenTab(3),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.l),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: c.mist,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: NavIcon(NavGlyph.home, color: c.primary, size: 30),
                  ),
                ),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.nextPrayer, style: type.metadata(c)),
                      Text(
                        prayerLabelOn(
                          contentL(context),
                          next.prayer,
                          next.local,
                        ),
                        style: type.editorialTitle(c, size: 28),
                      ),
                      Text(
                        h == 0
                            ? l.timeRemainingMinutes(m)
                            : l.timeRemaining(h, m),
                        style: type.metadata(c),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: c.quiet),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.mist.withValues(alpha: 0.6),
              border: Border(top: BorderSide(color: c.line)),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.s,
              vertical: Space.m,
            ),
            child: Row(
              children: [
                for (final e in five)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          prayerLabelOn(contentL(context), e.prayer, e.local),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type
                              .caption(c)
                              .copyWith(
                                color: e.prayer == next.prayer
                                    ? c.ink
                                    : c.quiet,
                                fontWeight: e.prayer == next.prayer
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          timeLabel(context, e.local),
                          textDirection: ui.TextDirection.ltr,
                          style: type
                              .label(c)
                              .copyWith(
                                color: e.prayer == next.prayer
                                    ? c.accentText
                                    : c.ink,
                                fontWeight: e.prayer == next.prayer
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 18,
                          height: 2,
                          color: e.prayer == next.prayer
                              ? c.accent
                              : Colors.transparent,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.l,
              Space.s,
              Space.l,
              Space.m,
            ),
            child: Text(
              basis,
              style: type.caption(c),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  /// Verse of the day on an illustrated card. The selection is a plain
  /// rotation through a fixed list and is marked unreviewed in the UI.
  Widget _discovery(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
    DateTime localNow,
  ) {
    final svc = widget.services;
    final ref = dailyVerseFor(localNow);
    final ayah = svc.quran.firstWhere(
      (a) => a.surah == ref.surah && a.ayah == ref.ayah,
    );
    final transId = svc.settings.value.translationIds.firstOrNull;
    final surah = svc.surahs[ref.surah - 1];
    const cream = Color(0xFFF4EBDA);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ReaderScreen(
                services: svc,
                surah: ref.surah,
                initialAyah: ref.ayah,
              ),
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Image.asset(
                    'assets/images/scenes/courtyard_arch_mosque.webp',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.3),
                  ),
                ),
              ),
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xFF10231A).withValues(alpha: 0.68),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Space.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.dailyVerse,
                      style: type.margin(c, color: const Color(0xFFE2C98F)),
                    ),
                    const SizedBox(height: Space.m),
                    Text(
                      ayah.text,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: AppType.quran,
                        fontSize: 28,
                        height: 2.0,
                        color: cream,
                      ),
                    ),
                    const SizedBox(height: Space.s),
                    if (transId != null)
                      FutureBuilder(
                        future: svc.translation(transId),
                        builder: (_, snap) {
                          final tr = snap.data;
                          if (tr == null) {
                            return const SizedBox(height: Space.xl);
                          }
                          final lang = tr.meta.id.split('.').first;
                          return Column(
                            children: [
                              Directionality(
                                textDirection: isRtlLanguage(lang)
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                child: Text(
                                  tr.verses['${ref.surah}:${ref.ayah}']!,
                                  textAlign: TextAlign.center,
                                  style: type
                                      .reading(c, lang: lang)
                                      .copyWith(fontSize: 16, color: cream),
                                ),
                              ),
                              const SizedBox(height: Space.m),
                              Text(
                                '${verseRef(context, surah, ref.ayah)}, ${isolate(tr.meta.name.trim())}',
                                textAlign: TextAlign.center,
                                style: type.margin(
                                  c,
                                  color: const Color(0xFFCBD3BE),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    const SizedBox(height: Space.s),
                    Text(
                      l.dailyVerseNote,
                      textAlign: TextAlign.center,
                      style: type.margin(c, color: const Color(0xFFE2C98F)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Where you stopped, with a progress bar.
  Widget _continue(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
  ) {
    final svc = widget.services;
    final last = svc.settings.value.lastRead;
    final surah = last == null ? null : svc.surahs[last.$1 - 1];
    final progress = surah == null
        ? 0.0
        : (last!.$2 / surah.ayat).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: CreamCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReaderScreen(
              services: svc,
              surah: last?.$1 ?? 1,
              initialAyah: last?.$2 ?? 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c.panel,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  surah?.arabicName ?? 'القرآن',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: AppType.quran,
                    fontSize: 17,
                    color: c.onPanel,
                  ),
                ),
              ),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah == null ? l.startReading : l.continueReading,
                    style: type.metadata(c),
                  ),
                  Text(
                    surah == null ? l.navQuran : surahLabel(context, surah),
                    style: type.editorialTitle(c, size: 22),
                  ),
                  if (surah != null) ...[
                    const SizedBox(height: Space.s),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: motion(
                          context,
                          const Duration(milliseconds: 900),
                        ),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 4,
                          color: c.primary,
                          backgroundColor: c.line,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(l.ayahLabel(last!.$2), style: type.caption(c)),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: c.quiet),
          ],
        ),
      ),
    );
  }

  /// Subjects as a typographic index, not a menu of cards. What is not ready
  /// is set in italic and says why.
  Widget _index(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    AppType type,
  ) {
    Widget line(
      String title,
      String? note, {
      VoidCallback? onTap,
      bool ready = true,
      bool last = false,
    }) {
      return InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.page,
            vertical: Space.l,
          ),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: c.line),
              bottom: last ? BorderSide(color: c.line) : BorderSide.none,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type
                          .editorialTitle(c, size: ready ? 30 : 22)
                          .copyWith(
                            color: ready ? c.ink : c.quiet,
                            fontStyle: ready
                                ? FontStyle.normal
                                : FontStyle.italic,
                          ),
                    ),
                    if (note != null) ...[
                      const SizedBox(height: Space.xs),
                      Text(note, style: type.margin(c)),
                    ],
                  ],
                ),
              ),
              if (ready) Icon(Icons.arrow_outward, size: 20, color: c.primary),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            0,
            Space.page,
            Space.m,
          ),
          child: Text(l.exploreTitle2, style: type.margin(c)),
        ),
        line(l.navQuran, l.learnTodayQuran, onTap: () => widget.onOpenTab(1)),
        line(l.navPrayer, l.learnTodayPrayer, onTap: () => widget.onOpenTab(3)),
        line(
          l.khatmTitle,
          l.khatmHint,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => KhatmScreen(services: widget.services),
            ),
          ),
        ),
        line(
          l.tasbihTitle,
          l.tasbihHint,
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const TasbihScreen())),
        ),
        line(
          '${l.learnSeerah}, ${l.learnHadith}, ${l.learnSunnah}',
          l.learnPending,
          ready: false,
          last: true,
        ),
      ],
    );
  }
}
