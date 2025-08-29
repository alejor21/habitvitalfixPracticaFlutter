import '../../domain/entities/habit.dart';

class HabitModel extends Habit {
  const HabitModel({
    required super.id,
    required super.title,
    required super.frequency,
    required super.targetPerDay,
    required super.createdAt,
    required super.completions,
  });

  factory HabitModel.fromJson(Map<String, dynamic> json) {
    final freq = HabitFrequency.values.firstWhere(
      (e) => e.name == json['frequency'],
      orElse: () => HabitFrequency.daily,
    );
    return HabitModel(
      id: json['id'],
      title: json['title'],
      frequency: freq,
      targetPerDay: json['targetPerDay'] ?? 1,
      createdAt: DateTime.parse(json['createdAt']),
      completions: Map<String, int>.from(json['completions'] ?? {}),
    );
    }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'frequency': frequency.name,
        'targetPerDay': targetPerDay,
        'createdAt': createdAt.toIso8601String(),
        'completions': completions,
      };
}
