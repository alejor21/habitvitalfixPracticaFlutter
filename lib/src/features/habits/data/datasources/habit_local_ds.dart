import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/habit.dart';
import '../models/habit_model.dart';

class HabitLocalDataSource {
  HabitLocalDataSource(this.prefs);
  final SharedPreferences prefs;

  static const key = 'habits_v1';

  Future<List<Habit>> getAll() async {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map((e) => HabitModel.fromJson(e)).toList();
  }

  Future<void> saveAll(List<Habit> habits) async {
    final list = habits
        .map((e) => HabitModel(
              id: e.id,
              title: e.title,
              frequency: e.frequency,
              targetPerDay: e.targetPerDay,
              createdAt: e.createdAt,
              completions: e.completions,
            ).toJson())
        .toList();
    await prefs.setString(key, jsonEncode(list));
  }
}
