import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class AddHabit {
  final HabitRepository repo;
  AddHabit(this.repo);
  Future<void> call(Habit habit) => repo.add(habit);
}
