import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../db.dart';
import '../task.dart';
import '../widgets.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<Task> _overdue = [];
  List<Task> _today = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = splitToday(await Db.all(), DateTime.now());
    if (mounted) {
      setState(() {
        _overdue = sortTasks(s.overdue);
        _today = sortTasks(s.today);
      });
    }
  }

  void _remove(Task t) => setState(() {
        _overdue.removeWhere((x) => x.id == t.id);
        _today.removeWhere((x) => x.id == t.id);
      });

  List<Widget> _section(String title, List<Task> tasks, {Color? color}) => [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text('$title (${tasks.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: color)),
        ),
        for (final t in tasks)
          TaskTile(
            key: ValueKey(t.id),
            task: t,
            onChanged: _load,
            onDeleted: () => _remove(t),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(DateFormat('EEEE, d MMMM', 'id_ID').format(DateTime.now()),
            style: Theme.of(context).textTheme.headlineSmall),
      ),
      if (_overdue.isEmpty && _today.isEmpty)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('Tidak ada tugas hari ini 🎉')),
        ),
      if (_overdue.isNotEmpty)
        ..._section('Terlambat', _overdue, color: Colors.red),
      if (_today.isNotEmpty) ..._section('Hari ini', _today),
    ]);
  }
}
