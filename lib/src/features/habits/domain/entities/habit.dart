import 'package:equatable/equatable.dart';

enum HabitFrequency { daily, weekly }

class Habit extends Equatable {
  final String id;
  final String title;
  final HabitFrequency frequency;
  final int targetPerDay; // p.e. 1 vez al día, o “minutos” si el hábito es tiempo
  final DateTime createdAt;
  /// Conteo por día (yyyy-MM-dd -> cantidad completada)
  final Map<String, int> completions;

  const Habit({
    required this.id,
    required this.title,
    required this.frequency,
    required this.targetPerDay,
    required this.createdAt,
    required this.completions,
  });

  int completedToday(String todayKey) => completions[todayKey] ?? 0;

  Habit copyWith({
    String? id,
    String? title,
    HabitFrequency? frequency,
    int? targetPerDay,
    DateTime? createdAt,
    Map<String, int>? completions,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      frequency: frequency ?? this.frequency,
      targetPerDay: targetPerDay ?? this.targetPerDay,
      createdAt: createdAt ?? this.createdAt,
      completions: completions ?? this.completions,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, frequency, targetPerDay, createdAt, completions];
}
