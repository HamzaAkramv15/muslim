import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../features/audio/reciters.dart';
import 'reciter_picker.dart';
import '../features/notifications/alert_planner.dart';
import '../features/prayer/methods.dart';
import '../features/prayer/schedule_service.dart';
import '../features/settings/settings.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'licences_screen.dart';
import 'location_picker.dart';
import 'method_picker.dart';

Future<void> openSettings(BuildContext context, AppServices services) =>
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SettingsScreen(services: services)));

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

  static const _defaultAlert =
      AlertSetting(enabled: false, style: AlertStyle.fiveTick);

  @override
  void initState() {
    super.initState();
    _svc.settings.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _svc.settings.removeListener(_changed);
    super.dispose();
  }

  Reciter _currentReciter(Settings s) => allReciters.firstWhere(
      (r) => r.id == (s.reciterId ?? reciters.first.id),
      orElse: () => reciters.first);

  Widget _check(bool on) => Icon(on ? Icons.check : null,
      color: context.colors.primary, size: 22);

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
              image: 'assets/images/scenes/village_street.webp'),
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
            title: s.method == null ? l.chooseMethod : methodName(l, s.method!.id),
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
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
            title: Text(l.ramadanSetting, style: t.titleMedium),
            subtitle: Text(l.ramadanSettingHint, style: t.bodySmall),
            value: s.ramadan,
            onChanged: (v) => _svc.settings.update(s.copyWith(ramadan: v)),
          ),
          SectionTitle(l.readerSettings),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
            title: Text(l.showTranslations, style: t.titleMedium),
            value: s.showTranslations,
            onChanged: (v) => _svc.settings.update(s.copyWith(showTranslations: v)),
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
            onChanged: (v) => _svc.settings.update(s.copyWith(arabicFontScale: v)),
          ),
          SectionTitle(l.translationsSetting),
          for (final id in bundledTranslationIds)
            FutureBuilder(
              future: _svc.translation(id),
              builder: (_, snap) {
                final meta = snap.data?.meta;
                return CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
                  value: s.translationIds.contains(id),
                  title: Text(meta?.name.trim() ?? id, style: t.titleMedium),
                  subtitle: meta == null ? null : Text(meta.translator.trim(), style: t.bodySmall),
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
            title: reciterLabel(context, _currentReciter(s).englishName,
                _currentReciter(s).arabicName),
            subtitle: (Localizations.localeOf(context).languageCode == 'ar'
                    ? null
                    : _currentReciter(s).arabicName) ??
                (_currentReciter(s).canHighlightAyah ? null : l.audioSurahOnly),
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ReciterPickerScreen(services: _svc))),
          ),
          SectionTitle(l.alertsSetting),
          for (final p in obligatoryPrayers)
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
              title: Text(prayerLabel(l, p), style: t.titleMedium),
              subtitle: Text(alertStyleLabel(l, (s.alerts[p] ?? _defaultAlert).style),
                  style: t.bodySmall),
              value: (s.alerts[p] ?? _defaultAlert).enabled,
              onChanged: (v) {
                final cur = s.alerts[p] ?? _defaultAlert;
                _svc.settings.update(s.copyWith(alerts: {
                  ...s.alerts,
                  p: AlertSetting(
                      enabled: v,
                      style: cur.style,
                      reminderMinutes: cur.reminderMinutes)
                }));
              },
            ),
          HairlineRow(
            title: alertStyleLabel(l, _commonStyle(s)),
            trailing: Icon(Icons.swap_horiz, color: c.quiet),
            onTap: () {
              final next = AlertStyle
                  .values[(_commonStyle(s).index + 1) % AlertStyle.values.length];
              _svc.settings.update(s.copyWith(alerts: {
                for (final p in obligatoryPrayers)
                  p: AlertSetting(
                      enabled: (s.alerts[p] ?? _defaultAlert).enabled,
                      style: next,
                      reminderMinutes: (s.alerts[p] ?? _defaultAlert).reminderMinutes)
              }));
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                Space.page, Space.l, Space.page, Space.s),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed:
                    s.place == null || s.method == null ? null : () => _applyAlerts(l),
                child: Text(l.save),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            child: Text(_alertNote ?? l.alertsReliability, style: t.labelMedium),
          ),
          const SizedBox(height: Space.xl),
          HairlineRow(
            title: l.licencesTitle,
            trailing: Icon(Icons.chevron_right, color: c.quiet),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const LicencesScreen())),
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
    Prayer.isha
  ];

  AlertStyle _commonStyle(Settings s) =>
      (s.alerts[Prayer.fajr] ?? _defaultAlert).style;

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
          : latinDigits(DateFormat.yMMMd(locale).format(r.plannedUntilUtc!.toLocal()));
      note = l.alertsPlannedUntil(r.scheduled, until) +
          (r.report?.note == null ? '' : '\n${r.report!.note}');
    }
    setState(() => _alertNote = note);
  }
}
