import '../repositories/habit_repository.dart';

class DeleteHabit {
  final HabitRepository repo;
  DeleteHabit(this.repo);
  Future<void> call(String id) => repo.delete(id);
}
