import 'package:flutter_test/flutter_test.dart';
import 'package:todoplanner/task.dart';

void main() {
  test('toMap/fromMap round-trip', () {
    final full = Task(
      id: 3,
      title: 'A',
      note: 'n',
      dueAt: DateTime(2026, 12, 22, 14),
      priority: 2,
      category: 'Kerja',
      remindBeforeMin: 30,
      done: true,
      createdAt: DateTime(2026, 12, 1),
    );
    final r = Task.fromMap(full.toMap());
    expect(r.toMap(), full.toMap());
    expect(r.dueAt, full.dueAt);
    expect(r.done, true);
    final empty = Task(title: 'B', createdAt: DateTime(2026, 12, 1));
    expect(empty.toMap().containsKey('id'), false);
    final e = Task.fromMap(empty.toMap());
    expect(e.dueAt, null);
    expect(e.note, null);
    expect(e.category, null);
    expect(e.remindBeforeMin, null);
    expect(e.priority, 1);
    expect(e.done, false);
  });

  test('reminderTime', () {
    final d = DateTime(2026, 12, 22, 14);
    expect(reminderTime(Task(title: 'x', dueAt: d, remindBeforeMin: 30)),
        DateTime(2026, 12, 22, 13, 30));
    expect(reminderTime(Task(title: 'x', dueAt: d)), null);
    expect(reminderTime(Task(title: 'x', remindBeforeMin: 10)), null);
  });

  test('reminderLabel', () {
    expect(kReminderOptions.map(reminderLabel).toList(), [
      'Tanpa pengingat', 'Tepat waktu', '10 menit sebelum',
      '30 menit sebelum', '1 jam sebelum', '1 hari sebelum',
    ]);
  });

  test('splitToday', () {
    final now = DateTime(2026, 12, 22, 10);
    Task t(String n, DateTime? d, {bool done = false}) =>
        Task(title: n, dueAt: d, done: done);
    final tasks = [
      t('od', DateTime(2026, 12, 21, 23, 59)),
      t('odDone', DateTime(2026, 12, 21, 23, 59), done: true),
      t('t0', DateTime(2026, 12, 22)),
      t('t1', DateTime(2026, 12, 22, 23, 59)),
      t('tmr', DateTime(2026, 12, 23)),
      t('nul', null),
    ];
    final r = splitToday(tasks, now);
    expect(r.overdue.map((e) => e.title), ['od']);
    expect(r.today.map((e) => e.title), ['t0', 't1']);
  });

  test('sortTasks', () {
    final d = DateTime(2026, 12, 22, 9);
    final a = Task(title: 'done', dueAt: DateTime(2026, 12, 22, 8), priority: 2, done: true);
    final b = Task(title: 'p0', dueAt: d, priority: 0);
    final c = Task(title: 'p2', dueAt: d, priority: 2);
    final n = Task(title: 'nodate');
    expect(sortTasks([a, b, c, n]).map((e) => e.title),
        ['p2', 'p0', 'nodate', 'done']);
  });
}
