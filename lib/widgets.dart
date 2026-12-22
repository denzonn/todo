import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'db.dart';
import 'screens/task_form.dart';
import 'task.dart';

Color priorityColor(int p) =>
    const [Colors.green, Colors.orange, Colors.red][p.clamp(0, 2)];

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onChanged,
    required this.onDeleted,
  });

  final Task task;
  final VoidCallback onChanged;

  /// Dipanggil sinkron saat digeser; parent wajib langsung membuang tile dari list-nya.
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final due = task.dueAt;
    final subtitle = [
      if (due != null) DateFormat('EEE, d MMM yyyy HH:mm', 'id_ID').format(due),
      if (task.category != null) task.category!,
    ].join(' · ');
    return Dismissible(
      key: ValueKey(task.id),
      background: Container(color: Colors.red),
      secondaryBackground: Container(color: Colors.red),
      onDismissed: (_) async {
        onDeleted();
        final messenger = ScaffoldMessenger.of(context);
        try {
          await Db.delete(task.id!);
          messenger.showSnackBar(SnackBar(
            content: const Text('Tugas dihapus'),
            action: SnackBarAction(
              label: 'Batal',
              onPressed: () async {
                await Db.insert(task);
                onChanged();
              },
            ),
          ));
        } finally {
          onChanged();
        }
      },
      child: ListTile(
        leading: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 6, height: 40, color: priorityColor(task.priority)),
          Checkbox(
            value: task.done,
            onChanged: (v) async {
              await Db.update(task.copyWith(done: v ?? false));
              onChanged();
            },
          ),
        ]),
        title: Text(task.title,
            style: task.done
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        onLongPress: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Hapus tugas ini?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Batal')),
                TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Hapus')),
              ],
            ),
          );
          if (ok != true) return;
          onDeleted();
          try {
            await Db.delete(task.id!);
          } finally {
            onChanged();
          }
        },
        onTap: () async {
          final changed = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                  builder: (_) => TaskFormScreen(task: task)));
          if (changed == true) onChanged();
        },
      ),
    );
  }
}
