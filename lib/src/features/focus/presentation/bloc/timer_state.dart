part of 'timer_bloc.dart';

class TimerState extends Equatable {
  final int total;
  final int remaining;
  final bool running;
  final bool finished;

  const TimerState({
    required this.total,
    required this.remaining,
    required this.running,
    required this.finished,
  });

  const TimerState.initial()
      : total = 0,
        remaining = 0,
        running = false,
        finished = false;

  TimerState copyWith({
    int? total,
    int? remaining,
    bool? running,
    bool? finished,
  }) => TimerState(
        total: total ?? this.total,
        remaining: remaining ?? this.remaining,
        running: running ?? this.running,
        finished: finished ?? this.finished,
      );

  @override
  List<Object?> get props => [total, remaining, running, finished];
}
