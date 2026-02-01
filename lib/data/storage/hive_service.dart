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
    // Keys are YYYY-MM-DD strings, which are naturally sortable.
    // Fetching and sorting keys is much lighter than loading all value objects.
    final sortedKeys = box.keys.cast<String>().toList()..sort((a, b) => b.compareTo(a));

    return sortedKeys
        .take(limit)
        .map((key) => box.get(key))
        .whereType<CheckIn>()
        .toList();
  }

  List<CheckIn> getAllCheckIns() {
    final box = _checkInBox;
    // Sort keys ascending (oldest first) for history charts
    final sortedKeys = box.keys.cast<String>().toList()..sort((a, b) => a.compareTo(b));

    return sortedKeys
        .map((key) => box.get(key))
        .whereType<CheckIn>()
        .toList();
  }
}
