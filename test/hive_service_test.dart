import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:myapp/data/models/check_in.dart';
import 'package:myapp/data/storage/hive_service.dart';

void main() {
  group('HiveService', () {
    late Directory tempDir;
    late Box<CheckIn> box;

    setUp(() async {
      // Create a temporary directory for Hive
      tempDir = await Directory.systemTemp.createTemp('hive_test');
      Hive.init(tempDir.path);
      // Only register if not already registered (Hive throws if registered twice)
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(CheckInAdapter());
      }
      box = await Hive.openBox<CheckIn>('checkIns');
    });

    tearDown(() async {
      await box.close();
      await Hive.close(); // Close Hive to prevent lock issues
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('getLatestCheckIns returns sorted check-ins', () async {
      final service = HiveService();

      // Add check-ins out of order
      final checkIn1 = CheckIn(
        date: DateTime(2023, 10, 25),
        energy: 5,
        focus: 5,
        mood: 5,
      );
      final checkIn2 = CheckIn(
        date: DateTime(2023, 10, 27), // Latest
        energy: 8,
        focus: 8,
        mood: 8,
      );
      final checkIn3 = CheckIn(
        date: DateTime(2023, 10, 26),
        energy: 6,
        focus: 6,
        mood: 6,
      );

      // We use addCheckIn from service to ensure keys are set correctly
      await service.addCheckIn(checkIn1);
      await service.addCheckIn(checkIn2);
      await service.addCheckIn(checkIn3);

      final result = service.getLatestCheckIns(3);

      expect(result.length, 3);
      expect(result[0].date.day, 27);
      expect(result[1].date.day, 26);
      expect(result[2].date.day, 25);
    });

    test('getLatestCheckIns respects limit', () async {
      final service = HiveService();

      for (int i = 1; i <= 10; i++) {
        await service.addCheckIn(CheckIn(
          date: DateTime(2023, 10, i),
          energy: 5,
          focus: 5,
          mood: 5,
        ));
      }

      final result = service.getLatestCheckIns(5);
      expect(result.length, 5);
      expect(result.first.date.day, 10);
      expect(result.last.date.day, 6);
    });
  });
}
