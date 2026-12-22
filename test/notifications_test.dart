import 'package:flutter_test/flutter_test.dart';
import 'package:todoplanner/notifications.dart';
import 'package:todoplanner/task.dart';

void main() {
  final now = DateTime(2026, 12, 22, 10);
  Task t({int? id = 1, DateTime? due, int? remind = 30, bool done = false}) =>
      Task(id: id, title: 'x', dueAt: due ?? DateTime(2026, 12, 22, 14),
          remindBeforeMin: remind, done: done);

  test('scheduleAt', () {
    expect(scheduleAt(t(), now), DateTime(2026, 12, 22, 13, 30));
    expect(scheduleAt(t(due: DateTime(2026, 12, 22, 10, 10)), now), isNull);
    expect(scheduleAt(t(done: true), now), isNull);
    expect(scheduleAt(t(id: null), now), isNull);
    expect(scheduleAt(t(remind: null), now), isNull);
  });
}
