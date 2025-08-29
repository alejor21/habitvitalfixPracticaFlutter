part of 'habit_list_bloc.dart';

enum HabitStatus { initial, loading, success, failure }

class HabitListState extends Equatable {
  final HabitStatus status;
  final List<Habit> habits;

  const HabitListState({required this.status, required this.habits});

  const HabitListState.initial()
      : status = HabitStatus.initial,
        habits = const [];

  HabitListState copyWith({HabitStatus? status, List<Habit>? habits}) =>
      HabitListState(status: status ?? this.status, habits: habits ?? this.habits);

  @override
  List<Object?> get props => [status, habits];
}
