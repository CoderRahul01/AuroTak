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
      tempDir = Directory.systemTemp.createTempSync();
      Hive.init(tempDir.path);
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(CheckInAdapter());
      }
      box = await Hive.openBox<CheckIn>('checkIns');
    });

    tearDown(() async {
      await box.close();
      await Hive.deleteBoxFromDisk('checkIns');
      tempDir.deleteSync(recursive: true);
    });

    test('getLatestCheckIns returns correct items in descending order', () async {
      final service = HiveService();

      // Add check-ins out of order (though current addCheckIn uses date keys so they sort automatically)
      // But we can manually put into box to test getLatestCheckIns logic independently of addCheckIn

      final date1 = DateTime(2023, 1, 1);
      final date2 = DateTime(2023, 1, 2);
      final date3 = DateTime(2023, 1, 3);

      final checkIn1 = CheckIn(date: date1, energy: 1, focus: 1, mood: 1);
      final checkIn2 = CheckIn(date: date2, energy: 2, focus: 2, mood: 2);
      final checkIn3 = CheckIn(date: date3, energy: 3, focus: 3, mood: 3);

      // Keys: "2023-01-01", "2023-01-02", "2023-01-03"
      await box.put(date1.toIso8601String().substring(0, 10), checkIn1);
      await box.put(date2.toIso8601String().substring(0, 10), checkIn2);
      await box.put(date3.toIso8601String().substring(0, 10), checkIn3);

      final result = service.getLatestCheckIns(2);

      expect(result.length, 2);
      expect(result[0].date, date3); // Latest
      expect(result[1].date, date2); // Second latest
    });

    test('getLatestCheckIns handles limit larger than size', () async {
      final service = HiveService();
      final date1 = DateTime(2023, 1, 1);
      final checkIn1 = CheckIn(date: date1, energy: 1, focus: 1, mood: 1);

      await box.put(date1.toIso8601String().substring(0, 10), checkIn1);

      final result = service.getLatestCheckIns(5);
      expect(result.length, 1);
      expect(result[0].date, date1);
    });

    test('getLatestCheckIns returns empty list when box is empty', () {
      final service = HiveService();
      final result = service.getLatestCheckIns(5);
      expect(result, isEmpty);
    });
  });
}
