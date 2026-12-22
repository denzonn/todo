import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todoplanner/db.dart';
import 'package:todoplanner/task.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('insert, update, delete', () async {
    await Db.init(path: inMemoryDatabasePath);
    final id = await Db.insert(Task(title: 'A', dueAt: DateTime(2026, 12, 22, 9)));
    var all = await Db.all();
    expect(all.length, 1);
    expect(all.first.id, id);
    expect(all.first.dueAt, DateTime(2026, 12, 22, 9));
    await Db.update(all.first.copyWith(title: 'B', done: true));
    all = await Db.all();
    expect(all.first.title, 'B');
    expect(all.first.done, true);
    await Db.delete(id);
    expect(await Db.all(), isEmpty);
  });
}
