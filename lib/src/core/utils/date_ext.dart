// lib/src/core/utils/date_ext.dart
extension YMD on DateTime {
  String get yMd =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}

/// Devuelve las llaves yyyy-MM-dd de los últimos [n] días (incluyendo hoy)
List<String> lastNDaysKeys(int n, {DateTime? now}) {
  final base = (now ?? DateTime.now());
  return List.generate(
    n,
    (i) => DateTime(
      base.year,
      base.month,
      base.day,
    ).subtract(Duration(days: i)).yMd,
  );
}

/// Calcula racha (streak) hacia atrás desde hoy.
/// Cuenta días consecutivos con completado >= targetPerDay.
int computeStreak(
  Map<String, int> completions,
  int targetPerDay, {
  DateTime? now,
}) {
  final keys = lastNDaysKeys(365, now: now); // margen grande
  int streak = 0;
  for (final k in keys) {
    final done = completions[k] ?? 0;
    if (done >= targetPerDay) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}
