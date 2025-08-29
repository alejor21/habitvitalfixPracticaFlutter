import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/timer_bloc.dart';

class FocusPage extends StatefulWidget {
  const FocusPage({super.key});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  final _minutes = TextEditingController(text: '25');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Focus (Pomodoro)')),
      body: Center(
        child: BlocBuilder<TimerBloc, TimerState>(
          builder: (context, s) {
            final mins = (s.remaining ~/ 60).toString().padLeft(2, '0');
            final secs = (s.remaining % 60).toString().padLeft(2, '0');

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.total == 0) ...[
                  const Text('Duración (min)'),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      controller: _minutes,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      final m = int.tryParse(_minutes.text) ?? 25;
                      context.read<TimerBloc>().add(TimerStarted(m * 60));
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Iniciar'),
                  ),
                ] else ...[
                  Text('$mins:$secs', style: const TextStyle(fontSize: 64)),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (s.total == 0) ? 0 : (1 - s.remaining / s.total),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (s.running)
                        FilledButton(
                          onPressed: () => context.read<TimerBloc>().add(const TimerPaused()),
                          child: const Text('Pausar'),
                        )
                      else
                        FilledButton(
                          onPressed: () => context.read<TimerBloc>().add(const TimerResumed()),
                          child: const Text('Reanudar'),
                        ),
                      OutlinedButton(
                        onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
                        child: const Text('Reiniciar'),
                      ),
                    ],
                  ),
                  if (s.finished) const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text('¡Buen trabajo! Tómate un descanso.'),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
