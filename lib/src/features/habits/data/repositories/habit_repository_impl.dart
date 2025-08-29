import 'package:uuid/uuid.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_local_ds.dart';

class HabitRepositoryImpl implements HabitRepository {
  HabitRepositoryImpl(this.ds);
  final HabitLocalDataSource ds;
  final _uuid = const Uuid();

  @override
  Future<void> add(Habit habit) async {
    final habits = await ds.getAll();
    final withId = habit.id.isEmpty
        ? habit.copyWith(id: _uuid.v4())
        : habit;
    habits.add(withId);
    await ds.saveAll(habits);
  }

  @override
  Future<void> delete(String id) async {
    final habits = await ds.getAll();
    habits.removeWhere((h) => h.id == id);
    await ds.saveAll(habits);
  }

  @override
  Future<List<Habit>> getAll() => ds.getAll();

  @override
  Future<Habit> toggleForDate({
    required String id,
    required String ymdKey,
    required int delta,
  }) async {
    final habits = await ds.getAll();
    final idx = habits.indexWhere((h) => h.id == id);
    if (idx == -1) throw Exception('Habit not found');
    final h = habits[idx];
    final newMap = Map<String, int>.from(h.completions);
    final current = newMap[ymdKey] ?? 0;
    final updated = (current + delta).clamp(0, 9999);
    newMap[ymdKey] = updated;
    final updatedHabit = h.copyWith(completions: newMap);
    habits[idx] = updatedHabit;
    await ds.saveAll(habits);
    return updatedHabit;
  }
}
