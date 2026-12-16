import 'package:intl/intl.dart' show DateFormat;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/audio/reciters.dart';
import 'reciter_picker.dart';
import '../features/notifications/alert_planner.dart';
import '../features/prayer/methods.dart';
import '../features/prayer/schedule_service.dart';
import '../features/audio/sound_preview.dart';
import '../features/quran/translation_importer.dart' show TranslationMeta;
import '../features/settings/settings.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'licences_screen.dart';
import 'location_picker.dart';
import 'method_picker.dart';

Future<void> openSettings(BuildContext context, AppServices services) =>
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SettingsScreen(services: services)),
    );

/// All choices live here. Nothing religious is preselected: method and Asr
/// are explicit, and the location is chosen by the user.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _alertNote;
  AppServices get _svc => widget.services;

  static const _defaultAlert = AlertSetting(
    enabled: false,
    style: AlertStyle.azan,
  );

  // Translation names are read after the page has finished opening, one file
  // at a time, so opening Settings never competes with its own animation.
  late final Future<void> _settled =
      WidgetsBinding.instance is WidgetsFlutterBinding
      ? Future<void>.delayed(const Duration(milliseconds: 700))
      : Future<void>.value();
  late final Map<String, Future<TranslationMeta?>> _metas = {
    for (final id in bundledTranslationIds)
      id: _settled.then((_) => _svc.translationMeta(id)),
  };

  @override
  void initState() {
    super.initState();
    _svc.settings.addListener(_changed);
    // Create the audio player while the page is quiet, not on the first tap.
    _settled.then((_) {
      if (mounted) soundPreview.warmUp();
    });
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _svc.settings.removeListener(_changed);
    super.dispose();
  }

  Reciter _currentReciter(Settings s) => allReciters.firstWhere(
    (r) => r.id == (s.reciterId ?? reciters.first.id),
    orElse: () => reciters.first,
  );

  Widget _check(bool on) =>
      Icon(on ? Icons.check : null, color: context.colors.primary, size: 22);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final s = _svc.settings.value;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          PageHeader(
            title: l.settingsTitle,
            back: true,
            image: 'assets/images/scenes/village_street.webp',
          ),
          SectionTitle(l.languageLabel),
          for (final (code, label) in [
            (null, l.languageSystem),
            ('en', 'English'),
            ('ar', 'العربية'),
          ])
            HairlineRow(
              title: label,
              trailing: _check(s.localeCode == code),
              onTap: () => _svc.settings.update(s.withLocale(code)),
            ),
          SectionTitle(l.contentLanguageLabel),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              0,
              Space.page,
              Space.s,
            ),
            child: Text(l.contentLanguageHint, style: t.labelMedium),
          ),
          for (final (code, label) in [
            (null, l.contentLanguageSame),
            ('en', 'English'),
            ('ar', 'العربية'),
          ])
            HairlineRow(
              title: label,
              trailing: _check(s.contentLocaleCode == code),
              onTap: () => _svc.settings.update(s.withContentLocale(code)),
            ),
          SectionTitle(l.locationLabel),
          HairlineRow(
            title: s.place?.name ?? l.chooseLocation,
            subtitle: s.place?.timeZone ?? l.chooseLocationHint,
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => pickLocation(context, _svc),
            last: true,
          ),
          SectionTitle(l.methodSetting),
          HairlineRow(
            title: s.method == null
                ? l.chooseMethod
                : methodName(l, s.method!.id),
            subtitle: s.method == null ? l.chooseMethodHint : null,
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => pickMethod(context, _svc),
          ),
          for (final (m, label) in [
            (AsrMethod.standard, l.asrStandard),
            (AsrMethod.hanafi, l.asrHanafi),
          ])
            HairlineRow(
              title: label,
              trailing: _check(s.asr == m),
              onTap: () => _svc.settings.update(s.copyWith(asr: m)),
            ),
          SectionTitle(l.appearanceTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Wrap(
              spacing: Space.s,
              runSpacing: Space.s,
              children: [
                for (final (id, label, icon) in [
                  ('system', l.appearanceSystem, Icons.brightness_auto),
                  ('light', l.appearanceLight, Icons.light_mode_outlined),
                  ('dark', l.appearanceDark, Icons.dark_mode_outlined),
                ])
                  ChoiceChip(
                    avatar: Icon(icon, size: 18),
                    label: Text(label),
                    selected: s.themeMode == id,
                    onSelected: (_) =>
                        _svc.settings.update(s.copyWith(themeMode: id)),
                  ),
              ],
            ),
          ),
          SectionTitle(l.transitionsSetting),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
            title: Text(l.transitionsToggle, style: t.titleMedium),
            subtitle: Text(l.transitionsHint, style: t.bodySmall),
            value: s.transitions,
            onChanged: (v) => _svc.settings.update(s.copyWith(transitions: v)),
          ),
          SectionTitle(l.readerSettings),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
            title: Text(l.showTranslations, style: t.titleMedium),
            value: s.showTranslations,
            onChanged: (v) =>
                _svc.settings.update(s.copyWith(showTranslations: v)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Text(l.textSizeSetting, style: t.bodySmall),
          ),
          Slider(
            min: 0.8,
            max: 1.6,
            divisions: 8,
            value: s.arabicFontScale,
            onChanged: (v) =>
                _svc.settings.update(s.copyWith(arabicFontScale: v)),
          ),
          SectionTitle(l.translationsSetting),
          for (final id in bundledTranslationIds)
            FutureBuilder<TranslationMeta?>(
              future: _metas[id],
              builder: (_, snap) {
                final meta = snap.data;
                return CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Space.page,
                  ),
                  value: s.translationIds.contains(id),
                  title: Text(meta?.name.trim() ?? id, style: t.titleMedium),
                  subtitle: meta == null
                      ? null
                      : Text(meta.translator.trim(), style: t.bodySmall),
                  onChanged: (v) {
                    final ids = [...s.translationIds];
                    v == true ? ids.add(id) : ids.remove(id);
                    _svc.settings.update(s.copyWith(translationIds: ids));
                  },
                );
              },
            ),
          SectionTitle(l.reciterSetting),
          HairlineRow(
            title: reciterLabel(
              context,
              _currentReciter(s).englishName,
              _currentReciter(s).arabicName,
            ),
            subtitle:
                (contentIsArabic(context)
                    ? null
                    : _currentReciter(s).arabicName) ??
                (_currentReciter(s).canHighlightAyah ? null : l.audioSurahOnly),
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReciterPickerScreen(services: _svc),
              ),
            ),
          ),
          SectionTitle(l.alertsSetting),
          FutureBuilder<bool>(
            // Re-checked whenever the page rebuilds (e.g. coming back from the
            // system settings screen).
            future: _exactAllowed,
            builder: (context, snap) {
              if (snap.data != false) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.l,
                  vertical: 4,
                ),
                child: CreamCard(
                  radius: 16,
                  color: c.mist,
                  onTap: () async {
                    await _svc.scheduler.openExactAlarmSettings();
                    if (mounted)
                      setState(
                        () =>
                            _exactAllowed = _svc.scheduler.exactAlarmsAllowed(),
                      );
                  },
                  child: Row(
                    children: [
                      Icon(Icons.alarm_off, color: c.error),
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Text(l.alertsExactOff, style: t.bodyMedium),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          for (final p in obligatoryPrayers) _alertCard(context, l, c, t, s, p),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Text(
              '${l.alertsAutoSaved} ${_alertNote ?? l.alertsReliability}',
              style: t.labelMedium,
            ),
          ),
          const SizedBox(height: Space.xl),
          HairlineRow(
            title: l.licencesTitle,
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const LicencesScreen())),
            last: true,
          ),
        ],
      ),
    );
  }

  static const obligatoryPrayers = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  Timer? _saveTimer;

  /// Asked once when the page opens and again after returning from the system
  /// screen. (Asking on every rebuild meant a call to the phone's system each
  /// time anything on this page changed.)
  late Future<bool> _exactAllowed = _svc.scheduler.exactAlarmsAllowed();

  /// Every change is saved and the alerts re-planned automatically after a
  /// short pause (so several taps in a row do one update). There is no Save
  /// button to forget.
  void _setAlert(Settings s, Prayer p, AlertSetting a) {
    _svc.settings.update(s.copyWith(alerts: {...s.alerts, p: a}));
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final cur = _svc.settings.value;
      if (cur.place == null || cur.method == null) return;
      _applyAlerts(AppLocalizations.of(context));
    });
  }

  /// One card per prayer: on/off, which sound (Azan 1, Azan 2, standard or
  /// silent) and the independent five-tick signal.
  Widget _alertCard(
    BuildContext context,
    AppLocalizations l,
    AppColors c,
    TextTheme t,
    Settings s,
    Prayer p,
  ) {
    final cur = s.alerts[p] ?? _defaultAlert;
    final main = cur.style;
    final tick = cur.fiveTick;
    AlertSetting make({bool? enabled, AlertStyle? style, bool? fiveTick}) =>
        AlertSetting(
          enabled: enabled ?? cur.enabled,
          style: style ?? main,
          reminderMinutes: cur.reminderMinutes,
          fiveTick: fiveTick ?? tick,
        );
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 4),
        child: CreamCard(
          radius: 16,
          padding: const EdgeInsets.fromLTRB(
            Space.l,
            Space.s,
            Space.l,
            Space.m,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      prayerLabel(contentL(context), p),
                      style: t.titleMedium,
                    ),
                  ),
                  Switch(
                    value: cur.enabled,
                    onChanged: (v) => _setAlert(s, p, make(enabled: v)),
                  ),
                ],
              ),
              if (cur.enabled) ...[
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final st in const [
                      AlertStyle.fiveTick,
                      AlertStyle.azan,
                      AlertStyle.azan2,
                      AlertStyle.azanRefaat,
                      AlertStyle.standard,
                      AlertStyle.silent,
                    ])
                      ChoiceChip(
                        label: Text(alertStyleLabel(l, st)),
                        selected: main == st,
                        onSelected: (_) => _setAlert(s, p, make(style: st)),
                      ),
                  ],
                ),
                if (previewKeyFor(main) != null)
                  ListenableBuilder(
                    listenable: soundPreview,
                    builder: (context, _) {
                      final key = previewKeyFor(main)!;
                      final on = soundPreview.playingKey == key;
                      return Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => playPreviewFor(main),
                          icon: Icon(
                            on
                                ? Icons.stop_circle_outlined
                                : Icons.volume_up_outlined,
                          ),
                          label: Text(on ? l.soundStop : l.soundHear),
                        ),
                      );
                    },
                  ),
                if (main != AlertStyle.fiveTick && main != AlertStyle.silent)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(l.alertFiveTickToggle, style: t.bodyMedium),
                    value: tick,
                    onChanged: (v) => _setAlert(s, p, make(fiveTick: v)),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _applyAlerts(AppLocalizations l) async {
    final r = await _svc.syncAlerts(requestPermission: true);
    if (!mounted) return;
    final locale = Localizations.localeOf(context).toString();
    String note;
    if (r.permissionDenied) {
      note = l.alertsPermissionDenied;
    } else if (r.nothingToSchedule) {
      note = l.alertsNothing;
    } else if (r.report != null && !r.report!.supported) {
      note = l.alertsUnsupported;
    } else {
      final until = r.plannedUntilUtc == null
          ? ''
          : latinDigits(
              DateFormat.yMMMd(locale).format(r.plannedUntilUtc!.toLocal()),
            );
      note =
          l.alertsPlannedUntil(r.scheduled, until) +
          (r.report?.note == null ? '' : '\n${r.report!.note}');
    }
    setState(() => _alertNote = note);
  }
}
