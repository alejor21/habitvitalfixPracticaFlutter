import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc(): super(const TimerState.initial()) {
    on<TimerStarted>(_onStarted);
    on<TimerPaused>(_onPaused);
    on<TimerResumed>(_onResumed);
    on<TimerReset>(_onReset);
    on<_Tick>(_onTick);
  }

  Timer? _timer;

  void _startTicker(int seconds) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const _Tick());
    });
  }

  Future<void> _onStarted(TimerStarted e, Emitter emit) async {
    emit(state.copyWith(total: e.seconds, remaining: e.seconds, running: true));
    _startTicker(e.seconds);
  }

  Future<void> _onPaused(TimerPaused e, Emitter emit) async {
    _timer?.cancel();
    emit(state.copyWith(running: false));
  }

  Future<void> _onResumed(TimerResumed e, Emitter emit) async {
    _startTicker(state.remaining);
    emit(state.copyWith(running: true));
  }

  Future<void> _onReset(TimerReset e, Emitter emit) async {
    _timer?.cancel();
    emit(const TimerState.initial());
  }

  Future<void> _onTick(_Tick e, Emitter emit) async {
    if (!state.running) return;
    final left = state.remaining - 1;
    if (left <= 0) {
      _timer?.cancel();
      emit(state.copyWith(remaining: 0, running: false, finished: true));
    } else {
      emit(state.copyWith(remaining: left));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
