import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../l10n/app_localizations.dart';
import 'adhkar_screen.dart';
import 'fasting_days_screen.dart';
import 'hijri_calendar_screen.dart';
import 'khatm_screen.dart';
import 'place_today.dart';
import 'tasbih_screen.dart';

/// One place for daily practice, sorted by what it is for. Prayer times stay
/// in the Prayer tab and the Quran in the Quran tab.
class WorshipScreen extends StatelessWidget {
  const WorshipScreen({super.key, required this.services});
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    void open(Widget Function() page) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => page()));
    final today = placeToday(services);
    Widget grid(List<WorshipTile> tiles) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: Space.m,
          crossAxisSpacing: Space.m,
          mainAxisExtent: 148,
        ),
        children: tiles,
      ),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.huge),
      children: [
        PageHeader(
          title: l.navWorship,
          image: dark
              ? 'assets/images/scenes/arch_night_lanterns.webp'
              : 'assets/images/scenes/courtyard_arch_mosque.webp',
        ),
        SectionTitle(l.worshipSecDaily),
        grid([
          WorshipTile(
            icon: Icons.wb_twilight_outlined,
            title: l.adhkarTitle,
            hint: l.adhkarRowHint,
            onTap: () =>
                open(() => AdhkarScreen(services: services, today: today)),
          ),
          WorshipTile(
            icon: Icons.touch_app_outlined,
            title: l.tasbihTitle,
            hint: l.tasbihHint,
            onTap: () => open(() => const TasbihScreen()),
          ),
        ]),
        SectionTitle(l.worshipSecPrayer),
        grid([
          WorshipTile(
            icon: Icons.water_drop_outlined,
            title: l.worshipTitle,
            hint: l.worshipRowHint,
            onTap: () => open(() => const WorshipGuidesScreen()),
          ),
          WorshipTile(
            icon: Icons.event_repeat_outlined,
            title: l.khatmTitle,
            hint: l.khatmTileHint,
            onTap: () => open(() => KhatmScreen(services: services)),
          ),
        ]),
        SectionTitle(l.worshipSecTime),
        grid([
          WorshipTile(
            icon: Icons.calendar_month_outlined,
            title: l.calendarTitle,
            hint: l.calendarRowHint,
            onTap: () => open(
              () => HijriCalendarScreen(services: services, today: today),
            ),
          ),
          WorshipTile(
            icon: Icons.event_available_outlined,
            title: l.fastingDaysTitle,
            hint: l.fastingDaysRowHint,
            onTap: () =>
                open(() => FastingDaysScreen(services: services, today: today)),
          ),
        ]),
      ],
    );
  }
}

/// A square entry: icon, name, one line of what it is.
class WorshipTile extends StatelessWidget {
  const WorshipTile({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });
  final IconData icon;
  final String title, hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return CreamCard(
      onTap: onTap,
      padding: const EdgeInsets.all(Space.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: c.primary, size: 28),
          const Spacer(),
          Text(
            title,
            style: t.titleSmall!.copyWith(fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: t.labelMedium!.copyWith(color: c.quiet),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
