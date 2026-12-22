import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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

  static Future<int> insert(Task t) => _db.insert('tasks', t.toMap());

  static Future<void> update(Task t) =>
      _db.update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  static Future<void> delete(int id) =>
      _db.delete('tasks', where: 'id = ?', whereArgs: [id]);

  // ponytail: all() + filter di memori, tambah query per tanggal kalau data ribuan.
  static Future<List<Task>> all() async =>
      (await _db.query('tasks')).map(Task.fromMap).toList();
}
