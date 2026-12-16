import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../features/prayer/methods.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';

/// The method is never chosen for the user; this dialog is the only way it is
/// set (besides the Profile screen).
Future<void> pickMethod(BuildContext context, AppServices services) async {
  final l = AppLocalizations.of(context);
  final current = services.settings.value.methodId;
  final chosen = await showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(l.methodSetting),
      children: [
        for (final m in methods)
          ListTile(
            title: Text(methodName(l, m.id)),
            subtitle: Text(
              m.ishaAngle != null
                  ? '${m.fajrAngle}° / ${m.ishaAngle}°'
                  : '${m.fajrAngle}° / +${m.ishaMinutesAfterMaghrib} min',
            ),
            trailing: m.id == current ? const Icon(Icons.check) : null,
            onTap: () => Navigator.of(ctx).pop(m.id),
          ),
      ],
    ),
  );
  if (chosen != null) {
    await services.settings.update(
      services.settings.value.copyWith(methodId: chosen),
    );
  }
}
