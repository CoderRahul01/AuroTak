import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:myapp/data/models/check_in.dart';
import 'package:myapp/main.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    // Initialize Hive with a temporary directory
    final tempDir = await Directory.systemTemp.createTemp();
    Hive.init(tempDir.path);
    Hive.registerAdapter(CheckInAdapter());
    await Hive.openBox<CheckIn>('checkIns');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('AuraTrackApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const AuraTrackApp(),
      ),
    );

    // Verify that the app title is present
    expect(find.text('AuraTrack'), findsOneWidget);
    expect(find.text('Welcome to AuraTrack!'), findsOneWidget);
  });
}
