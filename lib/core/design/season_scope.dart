import 'package:flutter/widgets.dart';

import '../../features/calendar/season.dart';

/// Gives every screen the current special period (or [Season.none]).
class SeasonScope extends InheritedWidget {
  const SeasonScope({super.key, required this.season, required super.child});
  final Season season;

  static Season of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SeasonScope>()?.season ??
      Season.none;

  @override
  bool updateShouldNotify(SeasonScope old) => old.season != season;
}
