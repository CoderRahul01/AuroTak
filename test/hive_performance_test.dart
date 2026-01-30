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
    final box = Hive.box<CheckIn>('checkIns');

    // Dates
    final date1 = DateTime(2023, 10, 24); // Oldest
    final date2 = DateTime(2023, 10, 25);
    final date3 = DateTime(2023, 10, 26);
    final date4 = DateTime(2023, 10, 27); // Newest

    final checkIns = [
      CheckIn(date: date2, energy: 5, focus: 5, mood: 5),
      CheckIn(date: date4, energy: 8, focus: 8, mood: 8),
      CheckIn(date: date3, energy: 6, focus: 6, mood: 6),
      CheckIn(date: date1, energy: 4, focus: 4, mood: 4),
    ];

    // Add them in mixed order to simulate real usage
    for (var c in checkIns) {
      await box.put(c.date.toIso8601String().substring(0, 10), c);
    }

    // Get top 3
    final latest = service.getLatestCheckIns(3);

    expect(latest.length, 3);
    // Should be sorted by date descending: date4, date3, date2
    expect(latest[0].date, date4);
    expect(latest[1].date, date3);
    expect(latest[2].date, date2);
  });
}
