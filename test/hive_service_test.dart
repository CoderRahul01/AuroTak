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
    // Register adapter only if not already registered (Hive throws if registered twice)
    if (!Hive.isAdapterRegistered(0)) {
       Hive.registerAdapter(CheckInAdapter());
    }

    // We open the box manually to prepare for HiveService
    await Hive.openBox<CheckIn>('checkIns');

    // Reset cache for isolation
    HiveService().clearCache();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('HiveService caching mechanism works', () async {
    final service = HiveService();

    // 1. Add some data
    final date1 = DateTime(2023, 1, 1);
    final date2 = DateTime(2023, 1, 2);

    await service.addCheckIn(CheckIn(date: date1, energy: 5, focus: 5, mood: 5));
    await service.addCheckIn(CheckIn(date: date2, energy: 6, focus: 6, mood: 6));

    // 2. Fetch all (should trigger sort and cache)
    final list1 = service.getAllCheckIns();
    expect(list1.length, 2);
    expect(list1.first.date, date2); // Sorted descending

    // 3. Fetch again (should return same instance from cache)
    final list2 = service.getAllCheckIns();
    expect(identical(list1, list2), true, reason: 'Should return cached list instance');

    // 4. Add new checkin (should invalidate cache)
    final date3 = DateTime(2023, 1, 3);
    await service.addCheckIn(CheckIn(date: date3, energy: 7, focus: 7, mood: 7));

    // 5. Fetch again (should be new list)
    final list3 = service.getAllCheckIns();
    expect(list3.length, 3);
    expect(list3.first.date, date3);
    expect(identical(list1, list3), false, reason: 'Should return new list after cache invalidation');
  });

  test('getLatestCheckIns uses cache and limit', () async {
    final service = HiveService();

    final date1 = DateTime(2023, 1, 1);
    final date2 = DateTime(2023, 1, 2);
    final date3 = DateTime(2023, 1, 3);

    await service.addCheckIn(CheckIn(date: date1, energy: 5, focus: 5, mood: 5));
    await service.addCheckIn(CheckIn(date: date2, energy: 6, focus: 6, mood: 6));
    await service.addCheckIn(CheckIn(date: date3, energy: 7, focus: 7, mood: 7));

    // Fetch latest 2
    final list = service.getLatestCheckIns(2);
    expect(list.length, 2);
    expect(list[0].date, date3);
    expect(list[1].date, date2);

    // Check internal cache was populated
    final all = service.getAllCheckIns();
    expect(all.length, 3);
  });
}
