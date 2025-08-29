part of 'habit_list_bloc.dart';

abstract class HabitListEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class HabitsLoaded extends HabitListEvent {}

class HabitAdded extends HabitListEvent {
  final Habit habit;
  HabitAdded(this.habit);
  @override
  List<Object?> get props => [habit];
}

class HabitDeleted extends HabitListEvent {
  final String id;
  HabitDeleted(this.id);
  @override
  List<Object?> get props => [id];
}

class HabitToggledToday extends HabitListEvent {
  final String id;
  final int delta; // +1 o -1
  HabitToggledToday(this.id, this.delta);
  @override
  List<Object?> get props => [id, delta];
}
