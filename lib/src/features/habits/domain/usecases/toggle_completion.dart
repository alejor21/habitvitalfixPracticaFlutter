import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class ToggleCompletion {
  final HabitRepository repo;
  ToggleCompletion(this.repo);
  Future<Habit> call(String id, String ymdKey, int delta) =>
      repo.toggleForDate(id: id, ymdKey: ymdKey, delta: delta);
}
