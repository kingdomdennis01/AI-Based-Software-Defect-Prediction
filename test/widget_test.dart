import 'package:flutter_test/flutter_test.dart';
import 'package:near_east/main.dart';
import 'package:near_east/state/session_controller.dart';

void main() {
  testWidgets('shows sign-in screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      DefectPredictApp(session: SessionController(bootstrap: false)),
    );
    await tester.pump();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
