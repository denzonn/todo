import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'db.dart';
import 'screens/all.dart';
import 'screens/calendar.dart';
import 'screens/task_form.dart';
import 'screens/today.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await Db.init();
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TodoPlanner',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  int _reload = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_index) {
        0 => TodayScreen(key: ValueKey(_reload)),
        1 => CalendarScreen(key: ValueKey(_reload)),
        _ => AllScreen(key: ValueKey(_reload)),
      },
      floatingActionButton: _index == 1
          ? null
          : FloatingActionButton(
              onPressed: () async {
                final saved = await Navigator.push<bool>(context,
                    MaterialPageRoute(builder: (_) => const TaskFormScreen()));
                if (saved == true) setState(() => _reload++);
              },
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Hari Ini'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Kalender'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Semua'),
        ],
      ),
    );
  }
}
