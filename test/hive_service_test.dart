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
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('getLatestCheckIns returns sorted check-ins', () async {
    final service = HiveService();

    // Add check-ins with random dates
    final checkIn1 = CheckIn(date: DateTime(2023, 10, 1), energy: 5, focus: 5, mood: 5);
    final checkIn2 = CheckIn(date: DateTime(2023, 10, 5), energy: 6, focus: 6, mood: 6);
    final checkIn3 = CheckIn(date: DateTime(2023, 10, 3), energy: 7, focus: 7, mood: 7);
    final checkIn4 = CheckIn(date: DateTime(2023, 10, 10), energy: 8, focus: 8, mood: 8);

    // Using addCheckIn to ensure keys are set correctly
    await service.addCheckIn(checkIn1);
    await service.addCheckIn(checkIn2);
    await service.addCheckIn(checkIn3);
    await service.addCheckIn(checkIn4);

    // Fetch latest 2
    final latest = service.getLatestCheckIns(2);

    expect(latest.length, 2);
    // Should be Oct 10 and Oct 5
    expect(latest[0].date, DateTime(2023, 10, 10));
    expect(latest[1].date, DateTime(2023, 10, 5));
  });

  test('getLatestCheckIns returns all if limit > count', () async {
    final service = HiveService();

    final checkIn1 = CheckIn(date: DateTime(2023, 10, 1), energy: 5, focus: 5, mood: 5);
    await service.addCheckIn(checkIn1);

    final latest = service.getLatestCheckIns(5);
    expect(latest.length, 1);
    expect(latest[0].date, DateTime(2023, 10, 1));
  });
}
