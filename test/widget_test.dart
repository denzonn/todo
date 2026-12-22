import 'package:flutter_test/flutter_test.dart';
import 'package:todoplanner/main.dart';

void main() {
  testWidgets('HomeShell menampilkan 3 tab', (tester) async {
    await tester.pumpWidget(const TodoApp());
    expect(find.text('Hari Ini'), findsWidgets);
    expect(find.text('Kalender'), findsWidgets);
    expect(find.text('Semua'), findsWidgets);
  });
}
