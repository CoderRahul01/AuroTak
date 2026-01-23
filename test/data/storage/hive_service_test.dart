import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:myapp/data/models/check_in.dart';
import 'package:myapp/data/storage/hive_service.dart';

void main() {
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

  test('getLatestCheckIns returns correct number of items sorted by date descending', () async {
    final service = HiveService();

    // Add check-ins in random order
    final checkIns = [
      CheckIn(date: DateTime(2023, 1, 1), energy: 5, focus: 5, mood: 5),
      CheckIn(date: DateTime(2023, 1, 3), energy: 7, focus: 7, mood: 7),
      CheckIn(date: DateTime(2023, 1, 2), energy: 6, focus: 6, mood: 6),
      CheckIn(date: DateTime(2023, 1, 5), energy: 8, focus: 8, mood: 8),
      CheckIn(date: DateTime(2023, 1, 4), energy: 2, focus: 2, mood: 2),
    ];

    for (var checkIn in checkIns) {
      await service.addCheckIn(checkIn);
    }

    final latest = service.getLatestCheckIns(3);

    expect(latest.length, 3);
    expect(latest[0].date, DateTime(2023, 1, 5));
    expect(latest[1].date, DateTime(2023, 1, 4));
    expect(latest[2].date, DateTime(2023, 1, 3));
  });

  test('getAllCheckIns returns all items sorted by date ascending', () async {
    final service = HiveService();

    // Add check-ins in random order
    final checkIns = [
      CheckIn(date: DateTime(2023, 1, 1), energy: 5, focus: 5, mood: 5),
      CheckIn(date: DateTime(2023, 1, 3), energy: 7, focus: 7, mood: 7),
      CheckIn(date: DateTime(2023, 1, 2), energy: 6, focus: 6, mood: 6),
    ];

    for (var checkIn in checkIns) {
      await service.addCheckIn(checkIn);
    }

    final all = service.getAllCheckIns();

    expect(all.length, 3);
    expect(all[0].date, DateTime(2023, 1, 1));
    expect(all[1].date, DateTime(2023, 1, 2));
    expect(all[2].date, DateTime(2023, 1, 3));
  });
}
