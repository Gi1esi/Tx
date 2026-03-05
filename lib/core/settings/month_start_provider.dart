import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'month_start_provider.g.dart';

const _kMonthStartDay = 'month_start_day';

@Riverpod(keepAlive: true)
class MonthStartDay extends _$MonthStartDay {
  @override
  int build() {
    // Load synchronously from cache — SharedPreferences is already initialised
    // by the time the app is running. Returns 1 (calendar month) as default.
    _loadAsync();
    return 1;
  }

  Future<void> _loadAsync() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_kMonthStartDay) ?? 1;
    if (saved != state) state = saved;
  }

  Future<void> setDay(int day) async {
    assert(day >= 1 && day <= 28);
    state = day;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMonthStartDay, day);
  }
}