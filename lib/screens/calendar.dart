import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart' hide isSameDay;

import '../db.dart';
import '../task.dart';
import '../widgets.dart';
import 'task_form.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  List<Task> _tasks = [];
  DateTime _selected = DateTime.now();
  DateTime _focused = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await Db.all();
    if (mounted) setState(() => _tasks = sortTasks(all));
  }

  List<Task> _on(DateTime day) =>
      _tasks.where((t) => t.dueAt != null && isSameDay(t.dueAt!, day)).toList();

  @override
  Widget build(BuildContext context) {
    final day = _on(_selected);
    return Scaffold(
      body: Column(children: [
        TableCalendar<Task>(
          locale: 'id_ID',
          firstDay: DateTime(2020),
          lastDay: DateTime(2100),
          focusedDay: _focused,
          calendarFormat: _format,
          availableCalendarFormats: const {
            CalendarFormat.month: 'Bulan',
            CalendarFormat.twoWeeks: '2 Minggu',
            CalendarFormat.week: 'Minggu',
          },
          selectedDayPredicate: (d) => isSameDay(d, _selected),
          eventLoader: _on,
          onDaySelected: (s, f) => setState(() {
            _selected = s;
            _focused = f;
          }),
          onFormatChanged: (f) => setState(() => _format = f),
          onPageChanged: (f) => _focused = f,
        ),
        const Divider(height: 1),
        Expanded(
          child: day.isEmpty
              ? const Center(child: Text('Tidak ada tugas'))
              : ListView(children: [
                  for (final t in day)
                    TaskTile(
                      key: ValueKey(t.id),
                      task: t,
                      onChanged: _load,
                      onDeleted: () => setState(
                          () => _tasks.removeWhere((x) => x.id == t.id)),
                    ),
                ]),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final saved = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                  builder: (_) => TaskFormScreen(initialDate: _selected)));
          if (saved == true) _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
