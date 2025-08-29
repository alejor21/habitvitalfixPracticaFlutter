import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'src/di/di.dart';
import 'src/features/habits/presentation/bloc/habit_list_bloc.dart';
import 'src/features/habits/presentation/pages/habits_page.dart';
import 'src/features/focus/presentation/bloc/timer_bloc.dart';
import 'src/features/focus/presentation/pages/focus_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const VitalTrackApp());
}

class VitalTrackApp extends StatelessWidget {
  const VitalTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<HabitListBloc>()..add(HabitsLoaded())),
        BlocProvider(create: (_) => TimerBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'VitalTrack',
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF6C63FF),
          useMaterial3: true,
        ),
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  int index = 0;

  final pages = const [HabitsPage(), FocusPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Hábitos'),
          NavigationDestination(icon: Icon(Icons.timer), label: 'Focus'),
        ],
      ),
    );
  }
}
