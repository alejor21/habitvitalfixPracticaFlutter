part of 'timer_bloc.dart';

abstract class TimerEvent extends Equatable {
  const TimerEvent();
  @override
  List<Object?> get props => [];
}

class TimerStarted extends TimerEvent {
  final int seconds;
  const TimerStarted(this.seconds);
}

class TimerPaused extends TimerEvent { const TimerPaused(); }

class TimerResumed extends TimerEvent { const TimerResumed(); }

class TimerReset extends TimerEvent { const TimerReset(); }

class _Tick extends TimerEvent { const _Tick(); }
