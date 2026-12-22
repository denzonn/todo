class Task {
  int? id;
  String title;
  String? note;
  DateTime? dueAt;
  int priority;
  String? category;
  int? remindBeforeMin;
  bool done;
  DateTime createdAt;

  Task({
    this.id,
    required this.title,
    this.note,
    this.dueAt,
    this.priority = 1,
    this.category,
    this.remindBeforeMin,
    this.done = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'note': note,
        'due_at': dueAt?.millisecondsSinceEpoch,
        'priority': priority,
        'category': category,
        'remind_before_min': remindBeforeMin,
        'done': done ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Task.fromMap(Map<String, Object?> m) => Task(
        id: m['id'] as int?,
        title: m['title'] as String,
        note: m['note'] as String?,
        dueAt: m['due_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['due_at'] as int),
        priority: m['priority'] as int,
        category: m['category'] as String?,
        remindBeforeMin: m['remind_before_min'] as int?,
        done: m['done'] == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
      );

  // ponytail: copyWith tidak bisa mengosongkan field nullable; tambah sentinel kalau UI butuh.
  Task copyWith({
    int? id,
    String? title,
    String? note,
    DateTime? dueAt,
    int? priority,
    String? category,
    int? remindBeforeMin,
    bool? done,
    DateTime? createdAt,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        note: note ?? this.note,
        dueAt: dueAt ?? this.dueAt,
        priority: priority ?? this.priority,
        category: category ?? this.category,
        remindBeforeMin: remindBeforeMin ?? this.remindBeforeMin,
        done: done ?? this.done,
        createdAt: createdAt ?? this.createdAt,
      );
}

const kCategories = ['Kerja', 'Kuliah', 'Pribadi'];
const kReminderOptions = <int?>[null, 0, 10, 30, 60, 1440];

String reminderLabel(int? min) => switch (min) {
      null => 'Tanpa pengingat',
      0 => 'Tepat waktu',
      10 => '10 menit sebelum',
      30 => '30 menit sebelum',
      60 => '1 jam sebelum',
      1440 => '1 hari sebelum',
      _ => '$min menit sebelum',
    };

DateTime? reminderTime(Task t) => t.dueAt == null || t.remindBeforeMin == null
    ? null
    : t.dueAt!.subtract(Duration(minutes: t.remindBeforeMin!));

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

({List<Task> overdue, List<Task> today}) splitToday(
    List<Task> tasks, DateTime now) {
  final start = DateTime(now.year, now.month, now.day);
  return (
    overdue: tasks
        .where((t) => !t.done && t.dueAt != null && t.dueAt!.isBefore(start))
        .toList(),
    today: tasks.where((t) => t.dueAt != null && isSameDay(t.dueAt!, now)).toList(),
  );
}

List<Task> sortTasks(List<Task> tasks) => [...tasks]..sort((a, b) {
    if (a.done != b.done) return a.done ? 1 : -1;
    if (a.dueAt != b.dueAt) {
      if (a.dueAt == null) return 1;
      if (b.dueAt == null) return -1;
      return a.dueAt!.compareTo(b.dueAt!);
    }
    return b.priority.compareTo(a.priority);
  });
