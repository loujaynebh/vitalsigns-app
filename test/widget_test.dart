import 'package:flutter_test/flutter_test.dart';
import 'package:vitalsigns_app/main.dart';

void main() {
  testWidgets('Dashboard se lance et affiche le titre',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VitalSignsApp());

    // Vérifie que le titre de l'AppBar est bien présent
    expect(find.text('Vital Signs Monitor'), findsOneWidget);
  });
}
