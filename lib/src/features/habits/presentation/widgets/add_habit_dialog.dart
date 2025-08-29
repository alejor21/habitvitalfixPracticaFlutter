import 'package:flutter/material.dart';
import '../../domain/entities/habit.dart';

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  int _target = 1;
  HabitFrequency _freq = HabitFrequency.daily;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo hábito'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Nombre (ej. Caminar 20 min)'),
              validator: (v) => (v==null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<HabitFrequency>(
              value: _freq,
              decoration: const InputDecoration(labelText: 'Frecuencia'),
              items: const [
                DropdownMenuItem(value: HabitFrequency.daily, child: Text('Diario')),
                DropdownMenuItem(value: HabitFrequency.weekly, child: Text('Semanal')),
              ],
              onChanged: (v) => setState(() => _freq = v ?? HabitFrequency.daily),
            ),
            const SizedBox(height: 8),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Objetivo por día'),
              keyboardType: TextInputType.number,
              initialValue: '1',
              onChanged: (v) => _target = int.tryParse(v) ?? 1,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              final habit = Habit(
                id: '',
                title: _title.text.trim(),
                frequency: _freq,
                targetPerDay: _target,
                createdAt: DateTime.now(),
                completions: const {},
              );
              Navigator.pop(context, habit);
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
