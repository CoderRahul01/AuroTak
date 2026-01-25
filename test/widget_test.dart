import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myapp/main.dart';
import 'package:provider/provider.dart';
import 'package:myapp/data/storage/hive_service.dart';
// We need to mock Hive or init it for test.
// But AuraTrackApp calls HiveService().init() in main(), not in build.
// Actually main calls it. AuraTrackApp assumes it's ready?
// AuraTrackApp uses ThemeProvider.

void main() {
  testWidgets('App renders main screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We need to provide the ThemeProvider since AuraTrackApp expects it?
    // No, AuraTrackApp creates it?
    // main.dart:
    // runApp(ChangeNotifierProvider(create: (_) => ThemeProvider(), child: AuraTrackApp()));
    // AuraTrackApp uses Consumer<ThemeProvider>.

    // So we need to wrap it.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    // Verify that our title is present.
    expect(find.text('AuraTrack'), findsOneWidget);
    expect(find.text('Check In'), findsOneWidget);
  });
}
