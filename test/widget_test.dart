import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    // Verify that the dashboard is shown.
    expect(find.text('Welcome to AuraTrack!'), findsOneWidget);
    expect(find.text('Check In'), findsOneWidget);
  });
}
