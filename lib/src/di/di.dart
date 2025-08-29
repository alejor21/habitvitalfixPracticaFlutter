import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/habits/data/datasources/habit_local_ds.dart';
import '../features/habits/data/repositories/habit_repository_impl.dart';
import '../features/habits/domain/repositories/habit_repository.dart';
import '../features/habits/domain/usecases/add_habit.dart';
import '../features/habits/domain/usecases/get_habits.dart';
import '../features/habits/domain/usecases/toggle_completion.dart';
import '../features/habits/domain/usecases/delete_habit.dart';
import '../features/habits/presentation/bloc/habit_list_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  sl.registerLazySingleton<HabitLocalDataSource>(
      () => HabitLocalDataSource(sl()));
  sl.registerLazySingleton<HabitRepository>(
      () => HabitRepositoryImpl(sl()));

  sl.registerFactory(() => AddHabit(sl()));
  sl.registerFactory(() => GetHabits(sl()));
  sl.registerFactory(() => ToggleCompletion(sl()));
  sl.registerFactory(() => DeleteHabit(sl()));

  sl.registerFactory(() => HabitListBloc(
        addHabit: sl(),
        getHabits: sl(),
        toggleCompletion: sl(),
        deleteHabit: sl(),
      ));
}
