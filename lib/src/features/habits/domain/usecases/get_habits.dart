import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class GetHabits {
  final HabitRepository repo;
  GetHabits(this.repo);
  Future<List<Habit>> call() => repo.getAll();
}
