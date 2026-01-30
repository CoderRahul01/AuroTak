import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('App renders DashboardScreen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    // Verify that the dashboard is shown.
    expect(find.text('AuraTrack'), findsOneWidget);
    expect(find.text('Welcome to AuraTrack!'), findsOneWidget);
  });
}
