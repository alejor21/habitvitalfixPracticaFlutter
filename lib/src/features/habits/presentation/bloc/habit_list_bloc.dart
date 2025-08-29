import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/date_ext.dart';
import '../../domain/entities/habit.dart';
import '../../domain/usecases/add_habit.dart';
import '../../domain/usecases/get_habits.dart';
import '../../domain/usecases/toggle_completion.dart';
import '../../domain/usecases/delete_habit.dart';

part 'habit_list_event.dart';
part 'habit_list_state.dart';

class HabitListBloc extends Bloc<HabitListEvent, HabitListState> {
  final AddHabit addHabit;
  final GetHabits getHabits;
  final ToggleCompletion toggleCompletion;
  final DeleteHabit deleteHabit;

  HabitListBloc({
    required this.addHabit,
    required this.getHabits,
    required this.toggleCompletion,
    required this.deleteHabit,
  }) : super(const HabitListState.initial()) {
    on<HabitsLoaded>(_onLoaded);
    on<HabitAdded>(_onAdded);
    on<HabitDeleted>(_onDeleted);
    on<HabitToggledToday>(_onToggledToday);
  }

  Future<void> _onLoaded(HabitsLoaded e, Emitter emit) async {
    emit(state.copyWith(status: HabitStatus.loading));
    final list = await getHabits();
    emit(state.copyWith(status: HabitStatus.success, habits: list));
  }

  Future<void> _onAdded(HabitAdded e, Emitter emit) async {
    await addHabit(e.habit);
    add(HabitsLoaded());
  }

  Future<void> _onDeleted(HabitDeleted e, Emitter emit) async {
    await deleteHabit(e.id);
    add(HabitsLoaded());
  }

  Future<void> _onToggledToday(HabitToggledToday e, Emitter emit) async {
    final today = DateTime.now().yMd;
    await toggleCompletion(e.id, today, e.delta);
    add(HabitsLoaded());
  }
}
