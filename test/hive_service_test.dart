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
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('getLatestCheckIns returns correct number of items and caches result', () async {
    final service = HiveService();
    await Hive.openBox<CheckIn>('checkIns');

    final box = Hive.box<CheckIn>('checkIns');
    final now = DateTime.now();
    // Populate with 10 items
    for (int i = 0; i < 10; i++) {
      final date = now.subtract(Duration(days: i));
      final checkIn = CheckIn(
        date: date,
        energy: 5,
        focus: 5,
        mood: 5,
        note: 'Note $i',
      );
      await box.put(date.toIso8601String().substring(0, 10), checkIn);
    }

    // First call
    final result1 = service.getLatestCheckIns(5);
    expect(result1.length, 5);
    // Should be the latest 5 (indices 0-4)
    expect(result1.first.note, 'Note 0'); // Note 0 is today (latest)

    // Second call (should come from cache, but result should be same)
    final result2 = service.getLatestCheckIns(5);
    expect(result2.length, 5);
    expect(result2.first.note, 'Note 0');

    // Modify data (add a future date)
    final futureDate = now.add(const Duration(days: 1));
    await service.addCheckIn(CheckIn(date: futureDate, energy: 10, focus: 10, mood: 10, note: 'Future'));

    // Cache should be cleared. Fetch again.
    final result3 = service.getLatestCheckIns(5);
    expect(result3.first.note, 'Future');
  });
}
