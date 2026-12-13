
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/app/app.dart';

void main() {
  testWidgets('MoneyTrack app dapat ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(const MoneyTrackApp());

    await tester.pumpAndSettle();

    expect(find.byType(MoneyTrackApp), findsOneWidget);
  });
}
