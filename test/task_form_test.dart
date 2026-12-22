import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todoplanner/screens/task_form.dart';

void main() {
  testWidgets('form menolak judul kosong', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(find.text('Judul wajib diisi'), findsOneWidget);
  });
}
