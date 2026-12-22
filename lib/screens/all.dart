import 'package:material_ui/material_ui.dart';

import '../db.dart';
import '../task.dart';
import '../widgets.dart';

class AllScreen extends StatefulWidget {
  const AllScreen({super.key});

  @override
  State<AllScreen> createState() => _AllScreenState();
}

class _AllScreenState extends State<AllScreen> {
  List<Task> _tasks = [];
  String? _category;
  bool _showDone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await Db.all();
    if (mounted) setState(() => _tasks = sortTasks(all));
  }

  @override
  Widget build(BuildContext context) {
    final shown = _tasks
        .where((t) =>
            (_showDone || !t.done) &&
            (_category == null || t.category == _category))
        .toList();
    return Column(children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          for (final c in [null, ...kCategories])
            Padding(
              padding: const EdgeInsets.all(4),
              child: ChoiceChip(
                label: Text(c ?? 'Semua'),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(4),
            child: FilterChip(
              label: const Text('Tampilkan selesai'),
              selected: _showDone,
              onSelected: (v) => setState(() => _showDone = v),
            ),
          ),
        ]),
      ),
      Expanded(
        child: shown.isEmpty
            ? const Center(child: Text('Belum ada tugas'))
            : ListView(children: [
                for (final t in shown)
                  TaskTile(
                    key: ValueKey(t.id),
                    task: t,
                    onChanged: _load,
                    onDeleted: () =>
                        setState(() => _tasks.removeWhere((x) => x.id == t.id)),
                  ),
              ]),
      ),
    ]);
  }
}
