import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('Dashboard smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    // Verify that our title is present.
    expect(find.text('Welcome to AuraTrack!'), findsOneWidget);
    expect(find.text('Check In'), findsOneWidget);
    expect(find.text('View Weekly Insights'), findsOneWidget);
  });
}
