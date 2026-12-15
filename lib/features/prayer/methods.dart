/// Calculation conventions. Values come only from registry entry
/// `prayer-method-definitions` (praytimes.org and adhan-js METHODS.md).
/// These are conventions, not an authority; the UI must show the method.
class CalculationMethod {
  const CalculationMethod({
    required this.id,
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutesAfterMaghrib,
    this.ramadanIshaExtraMinutes = 0,
    this.sourceId = 'prayer-method-definitions',
  }) : assert(ishaAngle != null || ishaMinutesAfterMaghrib != null);

  final String id;
  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutesAfterMaghrib;

  /// Added to Isha only when the caller says it is Ramadan. adhan-js lists a
  /// +30 minute adjustment for Umm al-Qura in Ramadan (120 min in total).
  final int ramadanIshaExtraMinutes;
  final String sourceId;
}

enum AsrMethod { standard, hanafi }

enum HighLatitudeRule { middleOfNight, oneSeventh, angleBased }

const methods = <CalculationMethod>[
  CalculationMethod(id: 'mwl', fajrAngle: 18, ishaAngle: 17),
  CalculationMethod(id: 'isna', fajrAngle: 15, ishaAngle: 15),
  CalculationMethod(id: 'egyptian', fajrAngle: 19.5, ishaAngle: 17.5),
  CalculationMethod(id: 'karachi', fajrAngle: 18, ishaAngle: 18),
  CalculationMethod(id: 'singapore', fajrAngle: 20, ishaAngle: 18),
  CalculationMethod(id: 'russia', fajrAngle: 16, ishaAngle: 15),
  CalculationMethod(
      id: 'makkah',
      fajrAngle: 18.5,
      ishaMinutesAfterMaghrib: 90,
      ramadanIshaExtraMinutes: 30),
];
