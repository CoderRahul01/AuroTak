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
    // Hive keys (date strings) are naturally sorted.
    // We access check-ins from the end of the box to get the latest ones efficiently
    // without loading all values into memory or sorting them.
    final List<CheckIn> result = [];
    final int count = box.length;

    // Iterate backwards from the last element
    for (var i = 0; i < limit && i < count; i++) {
      final checkIn = box.getAt(count - 1 - i);
      if (checkIn != null) {
        result.add(checkIn);
      }
    }

    return result;
  }
}
