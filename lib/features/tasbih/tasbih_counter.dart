import 'package:shared_preferences/shared_preferences.dart';

/// A plain counter with a target the user picks. It holds no religious text
/// and makes no claim about what to say or how many times: the number is the
/// user's own choice. State is stored on this device only.
class TasbihCounter {
  TasbihCounter._(this._prefs, this.count, this.target);

  static const _countKey = 'tasbih.count.v1';
  static const _targetKey = 'tasbih.target.v1';
  static const presets = [33, 99, 100];

  final SharedPreferences _prefs;
  int count;

  /// 0 means no target: the counter just counts up.
  int target;

  static Future<TasbihCounter> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return TasbihCounter._(
      p,
      p.getInt(_countKey) ?? 0,
      p.getInt(_targetKey) ?? 33,
    );
  }

  bool get reached => target > 0 && count >= target;

  /// 0..1 progress towards the target (0 when there is none).
  double get progress => target <= 0 ? 0 : (count / target).clamp(0.0, 1.0);

  /// Adds one. Returns true exactly when this tap reaches the target.
  Future<bool> tap() async {
    count++;
    await _prefs.setInt(_countKey, count);
    return target > 0 && count == target;
  }

  Future<void> reset() async {
    count = 0;
    await _prefs.setInt(_countKey, 0);
  }

  Future<void> setTarget(int value) async {
    target = value < 0 ? 0 : value;
    await _prefs.setInt(_targetKey, target);
  }
}
