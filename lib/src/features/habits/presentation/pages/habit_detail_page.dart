// lib/src/features/habits/presentation/pages/habit_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vitalfix/src/core/utils/date_ext.dart';
import 'package:vitalfix/src/features/habits/domain/entities/habit.dart';
import 'package:vitalfix/src/features/habits/presentation/bloc/habit_list_bloc.dart';

class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final keys = lastNDaysKeys(7);
    final days = keys.reversed
        .map((k) => _DayData(k, habit.completions[k] ?? 0))
        .toList();
    final maxVal = ([
      ...days.map((d) => d.value),
      habit.targetPerDay,
    ]..sort()).last.toDouble().clamp(1.0, double.infinity);

    final streak = computeStreak(habit.completions, habit.targetPerDay);

    return Scaffold(
      appBar: AppBar(title: Text(habit.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Resumen
            Row(
              children: [
                _Metric(title: 'Racha', value: '$streak 🔥'),
                const SizedBox(width: 12),
                _Metric(title: 'Objetivo', value: '${habit.targetPerDay}/día'),
              ],
            ),
            const SizedBox(height: 24),

            // Gráfica de barras simple (7 días)
            _BarChart(days: days, maxVal: maxVal, target: habit.targetPerDay),

            const SizedBox(height: 24),

            // Acciones rápidas (sumar/restar hoy)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.read<HabitListBloc>().add(
                      HabitToggledToday(habit.id, 1),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Sumar hoy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.read<HabitListBloc>().add(
                      HabitToggledToday(habit.id, -1),
                    ),
                    icon: const Icon(Icons.remove),
                    label: const Text('Restar hoy'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: hint)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayData {
  _DayData(this.key, this.value);
  final String key;
  final int value;
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.days,
    required this.maxVal,
    required this.target,
  });
  final List<_DayData> days;
  final double maxVal;
  final int target;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return SizedBox(
      height: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in days) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Barra
                  LayoutBuilder(
                    builder: (ctx, c) {
                      final h = (d.value / maxVal).clamp(0.0, 1.0) * (160 - 30);
                      final ok = d.value >= target;
                      return Container(
                        height: h,
                        decoration: BoxDecoration(
                          color: ok ? color.primary : color.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _shortLabel(d.key),
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (d != days.last) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  String _shortLabel(String ymd) {
    final parts = ymd.split('-'); // yyyy-mm-dd
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    return '$d/$m';
  }
}
