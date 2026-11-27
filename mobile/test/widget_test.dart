import 'package:flutter_test/flutter_test.dart';
import 'package:petmate/main.dart';

void main() {
  testWidgets('PetMate renders its dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const PetMateApp());
    expect(find.text("Bailey's bowl"), findsOneWidget);
    expect(find.text('Next meal'), findsOneWidget);
  });
}
