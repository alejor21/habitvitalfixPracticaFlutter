import '../entities/habit.dart';

abstract class HabitRepository {
  Future<List<Habit>> getAll();
  Future<void> add(Habit habit);
  Future<void> delete(String id);
  Future<Habit> toggleForDate({required String id, required String ymdKey, required int delta});
}
