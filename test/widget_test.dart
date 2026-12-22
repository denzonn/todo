import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todoplanner/db.dart';
import 'package:todoplanner/main.dart';

void main() {
  testWidgets('HomeShell menampilkan 3 tab', (tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('id_ID');
    await tester.runAsync(() => Db.init(path: inMemoryDatabasePath));
    await tester.pumpWidget(const TodoApp());
    expect(find.text('Hari Ini'), findsWidgets);
    expect(find.text('Kalender'), findsWidgets);
    expect(find.text('Semua'), findsWidgets);
  });
}
