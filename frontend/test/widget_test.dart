import 'package:flutter_test/flutter_test.dart';
import 'package:smart_canteen/main.dart';

void main() {
  testWidgets('SmartCanteen affiche la page d’accueil',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCanteenApp());

    expect(find.text('SmartCanteen'), findsOneWidget);
    expect(find.text('Bienvenue sur SmartCanteen !'), findsOneWidget);
  });
}
