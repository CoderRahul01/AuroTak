import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    expect(find.text('AuraTrack'), findsOneWidget);
    expect(find.text('Check In'), findsOneWidget);
  });
}
