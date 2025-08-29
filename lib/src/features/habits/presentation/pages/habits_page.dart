// lib/src/features/habits/presentation/pages/habits_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vitalfix/src/features/habits/domain/entities/habit.dart';
import 'package:vitalfix/src/features/habits/presentation/bloc/habit_list_bloc.dart';
import 'package:vitalfix/src/features/habits/presentation/widgets/add_habit_dialog.dart';
import 'package:vitalfix/src/core/utils/date_ext.dart';
import 'habit_detail_page.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hábitos saludables'),
        actions: const [
          // Podrías poner un botón de settings / tema aquí
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final habit = await showDialog<Habit>(
            context: context,
            builder: (_) => const AddHabitDialog(),
          );
          if (habit != null) {
            context.read<HabitListBloc>().add(HabitAdded(habit));
          }
        },
        label: const Text('Nuevo hábito'),
        icon: const Icon(Icons.add),
      ),
      body: BlocBuilder<HabitListBloc, HabitListState>(
        builder: (context, state) {
          if (state.status == HabitStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.habits.isEmpty) {
            return const _EmptyView();
          }

          final todayKey = DateTime.now().yMd;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              final crossAxis = isWide ? 2 : 1;

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxis,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: isWide ? 2.4 : 1.9,
                ),
                itemCount: state.habits.length,
                itemBuilder: (context, i) {
                  final h = state.habits[i];
                  final done = h.completedToday(todayKey);

                  // Progreso como double (arregla error de tipo)
                  final progress = (h.targetPerDay == 0)
                      ? 0.0
                      : (done / h.targetPerDay).clamp(0.0, 1.0).toDouble();

                  final streak = computeStreak(h.completions, h.targetPerDay);

                  return _HabitCard(
                    habit: h,
                    progress: progress,
                    doneToday: done,
                    streak: streak,
                    onAdd: () => context.read<HabitListBloc>().add(
                      HabitToggledToday(h.id, 1),
                    ),
                    onRemove: () => context.read<HabitListBloc>().add(
                      HabitToggledToday(h.id, -1),
                    ),
                    onOpen: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HabitDetailPage(habit: h),
                      ),
                    ),
                    onDelete: () =>
                        context.read<HabitListBloc>().add(HabitDeleted(h.id)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.spa, size: 64),
            const SizedBox(height: 12),
            const Text(
              'Crea tu primer hábito 💪',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Empieza pequeño: 10 min de caminata, 8 vasos de agua, 5 min de respiración…',
              style: TextStyle(color: Theme.of(context).hintColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.progress,
    required this.doneToday,
    required this.streak,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
    required this.onDelete,
  });

  final Habit habit;
  final double progress;
  final int doneToday;
  final int streak;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final gradient = LinearGradient(
      colors: [
        color.primary.withOpacity(0.12),
        color.tertiary.withOpacity(0.10),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.outlineVariant.withOpacity(0.4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      habit.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StreakChip(streak: streak),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Eliminar',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),

              // 7-días mini heatmap
              const SizedBox(height: 4),
              _WeekMiniRow(habit: habit),

              // Progress + acciones
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(value: progress),
                        const SizedBox(height: 6),
                        Text(
                          'Hoy: $doneToday / ${habit.targetPerDay}',
                          style: TextStyle(
                            color: Theme.of(context).hintColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: '-1',
                    onPressed: onRemove,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    tooltip: '+1',
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department, size: 16),
          const SizedBox(width: 4),
          Text('$streak'),
        ],
      ),
    );
  }
}

class _WeekMiniRow extends StatelessWidget {
  const _WeekMiniRow({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final keys = lastNDaysKeys(7);
    final reversed = keys.reversed.toList(); // mostrar Lun..Hoy
    final color = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (final k in reversed) ...[
          _Dot(filled: (habit.completions[k] ?? 0) >= habit.targetPerDay),
          if (k != reversed.last) const SizedBox(width: 6),
        ],
        const Spacer(),
        Icon(Icons.chevron_right, color: color.onSurfaceVariant),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.filled});
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: filled ? color.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: filled ? Colors.transparent : color.outlineVariant,
        ),
      ),
    );
  }
}
