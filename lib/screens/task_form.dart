import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../db.dart';
import '../task.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task, this.initialDate});

  final Task? task;
  final DateTime? initialDate;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _note = TextEditingController(text: widget.task?.note);
  DateTime? _date;
  TimeOfDay? _time;
  late int _priority = widget.task?.priority ?? 1;
  String? _category;
  int? _remind;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    final due = t?.dueAt ?? widget.initialDate;
    if (due != null) _date = DateTime(due.year, due.month, due.day);
    if (t?.dueAt != null) _time = TimeOfDay.fromDateTime(t!.dueAt!);
    _category = t?.category;
    _remind = t?.remindBeforeMin;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null) setState(() => _time = t);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _saving = true;
    final old = widget.task;
    final date = _date;
    final time = _time ?? const TimeOfDay(hour: 9, minute: 0);
    final note = _note.text.trim();
    final task = Task(
      id: old?.id,
      title: _title.text.trim(),
      note: note.isEmpty ? null : note,
      dueAt: date == null
          ? null
          : DateTime(date.year, date.month, date.day, time.hour, time.minute),
      priority: _priority,
      category: _category,
      remindBeforeMin: date == null ? null : _remind,
      done: old?.done ?? false,
      createdAt: old?.createdAt,
    );
    try {
      if (old == null) {
        await Db.insert(task);
      } else {
        await Db.update(task);
      }
    } catch (_) {
      _saving = false;
      rethrow;
    }
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus tugas?'),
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
    if (ok != true || _saving) return;
    _saving = true;
    await Db.delete(widget.task!.id!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.task != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Tugas' : 'Tugas Baru'),
        actions: [
          if (editing)
            IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Hapus',
                onPressed: _saving ? null : _delete),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Judul wajib diisi' : null,
            ),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Catatan'),
              maxLines: null,
            ),
            const SizedBox(height: 16),
            Row(children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(_date == null
                    ? 'Tanggal'
                    : DateFormat('d MMM yyyy', 'id_ID').format(_date!)),
                onPressed: _pickDate,
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.schedule),
                label: Text(_time == null
                    ? 'Jam'
                    : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'),
                onPressed: _pickTime,
              ),
              if (_date != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Hapus tanggal',
                  onPressed: () => setState(() {
                    _date = null;
                    _time = null;
                    _remind = null;
                  }),
                ),
            ]),
            const SizedBox(height: 16),
            const Text('Prioritas'),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Rendah')),
                ButtonSegment(value: 1, label: Text('Sedang')),
                ButtonSegment(value: 2, label: Text('Tinggi')),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Tanpa kategori')),
                for (final c in kCategories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              key: ValueKey(_remind),
              initialValue: _remind,
              decoration: const InputDecoration(labelText: 'Pengingat'),
              items: [
                for (final m in kReminderOptions)
                  DropdownMenuItem(value: m, child: Text(reminderLabel(m))),
              ],
              onChanged:
                  _date == null ? null : (v) => setState(() => _remind = v),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
