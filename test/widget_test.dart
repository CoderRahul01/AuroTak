import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    // Verify that our app shows the dashboard.
    expect(find.text('Welcome to AuraTrack!'), findsOneWidget);
    expect(find.text('Check In'), findsOneWidget);
  });
}
