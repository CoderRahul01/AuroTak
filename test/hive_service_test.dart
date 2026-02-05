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
      await Hive.deleteFromDisk();
    });

    test('getLatestCheckIns returns correct items sorted descending', () async {
      final service = HiveService();

      final c1 = CheckIn(date: DateTime(2023, 1, 1), energy: 1, focus: 1, mood: 1);
      final c2 = CheckIn(date: DateTime(2023, 1, 3), energy: 3, focus: 3, mood: 3);
      final c3 = CheckIn(date: DateTime(2023, 1, 2), energy: 2, focus: 2, mood: 2);

      await service.addCheckIn(c1);
      await service.addCheckIn(c2);
      await service.addCheckIn(c3);

      final latest = service.getLatestCheckIns(2);

      expect(latest.length, 2);
      // Expecting newest first
      expect(latest[0].date.year, 2023);
      expect(latest[0].date.month, 1);
      expect(latest[0].date.day, 3);

      expect(latest[1].date.day, 2);
    });
  });
}
