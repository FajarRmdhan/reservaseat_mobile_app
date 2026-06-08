import 'package:flutter_test/flutter_test.dart';

import 'package:reservaseat_mobile_app/main.dart';

void main() {
  testWidgets('shows customer auth screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ReservaSeatApp());

    expect(find.text('ReservaSeat'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });
}
