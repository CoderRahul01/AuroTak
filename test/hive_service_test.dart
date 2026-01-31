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
      await Hive.openBox<CheckIn>('checkIns');
    });

    tearDown(() async {
      await Hive.close();
      await tempDir.delete(recursive: true);
    });

    test('getLatestCheckIns returns sorted check-ins', () async {
      final service = HiveService();

      // Dates: 1st, 5th, 3rd of October 2023
      final date1 = DateTime(2023, 10, 1);
      final date2 = DateTime(2023, 10, 5);
      final date3 = DateTime(2023, 10, 3);

      final checkIn1 = CheckIn(date: date1, energy: 5, focus: 5, mood: 5);
      final checkIn2 = CheckIn(date: date2, energy: 6, focus: 6, mood: 6);
      final checkIn3 = CheckIn(date: date3, energy: 7, focus: 7, mood: 7);

      // Add out of order
      await service.addCheckIn(checkIn1);
      await service.addCheckIn(checkIn2);
      await service.addCheckIn(checkIn3);

      // Request latest 2
      final result = service.getLatestCheckIns(2);

      expect(result.length, 2);
      // Expected order: date2 (Latest), then date3
      expect(result[0].date.day, 5);
      expect(result[1].date.day, 3);
    });
  });
}
