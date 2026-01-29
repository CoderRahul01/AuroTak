import 'package:hive_flutter/hive_flutter.dart';
import 'package:myapp/data/models/check_in.dart';

class HiveService {
  static const String _checkInBoxName = 'checkIns';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(CheckInAdapter());
    await Hive.openBox<CheckIn>(_checkInBoxName);
  }

  Box<CheckIn> get _checkInBox => Hive.box<CheckIn>(_checkInBoxName);

  Future<void> addCheckIn(CheckIn checkIn) async {
    final box = _checkInBox;
    // Use date as key to prevent duplicates for the same day
    await box.put(checkIn.date.toIso8601String().substring(0, 10), checkIn);
  }

  CheckIn? getCheckInForDate(DateTime date) {
    final box = _checkInBox;
    return box.get(date.toIso8601String().substring(0, 10));
  }

  List<CheckIn> getLatestCheckIns(int limit) {
    final box = _checkInBox;
    // Keys are stored as "YYYY-MM-DD" strings, so sorting them gives chronological order.
    // Optimization: Sort keys (strings) instead of loading and sorting all value objects.
    // This reduces memory usage and processing time when the number of check-ins is large.
    final keys = box.keys.cast<String>().toList()..sort((a, b) => b.compareTo(a));

    return keys
        .take(limit)
        .map((key) => box.get(key))
        .whereType<CheckIn>()
        .toList();
  }
}
