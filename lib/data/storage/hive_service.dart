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

  List<CheckIn> getAllCheckIns() {
    return _checkInBox.values.toList();
  }

  List<CheckIn> getLatestCheckIns(int limit) {
    final box = _checkInBox;
    // Optimization: Sort keys first (Strings) to avoid deserializing all objects.
    // Keys are YYYY-MM-DD, so lexicographical sort works for dates.
    final keys = box.keys.whereType<String>().toList();
    keys.sort((a, b) => b.compareTo(a)); // Descending

    final latestKeys = keys.take(limit);
    final List<CheckIn> results = [];
    for (final key in latestKeys) {
      final checkIn = box.get(key);
      if (checkIn != null) {
        results.add(checkIn);
      }
    }
    return results;
  }
}
