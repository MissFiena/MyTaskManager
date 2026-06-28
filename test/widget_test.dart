import 'package:flutter_test/flutter_test.dart';
import 'package:mytaskmanager/main.dart';

void main() {
  testWidgets('Counter value smoke test', (WidgetTester tester) async {
    // Memanggil nama app baru kita yang betul
    await tester.pumpWidget(const MyTaskManagerApp());
  });
}

