import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'notifications.dart';
import 'task.dart';

class Db {
  static late Database _db;

  static Future<void> init({String? path}) async {
    _db = await openDatabase(
      path ?? join(await getDatabasesPath(), 'todoplanner.db'),
      version: 1,
      onCreate: (db, _) => db.execute('''
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  note TEXT,
  due_at INTEGER,
  priority INTEGER,
  category TEXT,
  remind_before_min INTEGER,
  done INTEGER,
  created_at INTEGER
)'''),
    );
  }

  static Future<int> insert(Task t) async {
    final id = await _db.insert('tasks', t.toMap());
    await Notif.sync(t.copyWith(id: id));
    return id;
  }

  static Future<void> update(Task t) async {
    await _db.update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
    await Notif.sync(t);
  }

  static Future<void> delete(int id) async {
    await _db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    await Notif.cancel(id);
  }

  // ponytail: all() + filter di memori, tambah query per tanggal kalau data ribuan.
  static Future<List<Task>> all() async =>
      (await _db.query('tasks')).map(Task.fromMap).toList();
}
