import 'package:material_ui/material_ui.dart';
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

  testWidgets('Simpan dua kali cepat hanya menyimpan satu tugas', (tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('id_ID');
    await tester.runAsync(() => Db.init(path: inMemoryDatabasePath));
    await tester.pumpWidget(const TodoApp());
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Tes');
    await tester.tap(find.text('Simpan'));
    await tester.tap(find.text('Simpan'), warnIfMissed: false);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(Db.all))!.length, 1);
    expect(find.byType(HomeShell), findsOneWidget);
  });
}
