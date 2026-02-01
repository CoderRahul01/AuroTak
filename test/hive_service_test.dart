import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:myapp/data/models/check_in.dart';
import 'package:myapp/data/storage/hive_service.dart';

void main() {
  group('HiveService', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp();
      Hive.init(tempDir.path);
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(CheckInAdapter());
      }
      // CheckInAdapter typeId is 0, based on check_in.g.dart

      await Hive.openBox<CheckIn>('checkIns');
    });

    tearDown(() async {
      await Hive.close();
      try {
        await tempDir.delete(recursive: true);
      } catch (e) {
        // ignore
      }
    });

    test('getLatestCheckIns returns sorted check-ins', () async {
      final service = HiveService();

      final today = DateTime(2023, 10, 27);
      final yesterday = DateTime(2023, 10, 26);
      final twoDaysAgo = DateTime(2023, 10, 25);
      final threeDaysAgo = DateTime(2023, 10, 24);

      // Add out of order
      // We use addCheckIn to ensure we use the same key logic (YYYY-MM-DD)
      await service.addCheckIn(CheckIn(date: yesterday, energy: 5, focus: 5, mood: 5));
      await service.addCheckIn(CheckIn(date: today, energy: 6, focus: 6, mood: 6));
      await service.addCheckIn(CheckIn(date: threeDaysAgo, energy: 4, focus: 4, mood: 4));
      await service.addCheckIn(CheckIn(date: twoDaysAgo, energy: 3, focus: 3, mood: 3));

      final latest = service.getLatestCheckIns(3);

      expect(latest.length, 3);
      // Expected order: Today, Yesterday, TwoDaysAgo
      expect(latest[0].date, today);
      expect(latest[1].date, yesterday);
      expect(latest[2].date, twoDaysAgo);
    });
  });
}
