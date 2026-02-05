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
    final box = _checkInBox;
    return box.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  List<CheckIn> getLatestCheckIns(int limit) {
    final box = _checkInBox;
    // Optimization: Sort keys (strings) instead of CheckIn objects to avoid
    // deserializing all items when we only need the latest few.
    final keys = box.keys.cast<String>().toList()..sort();

    // Take the last 'limit' keys (latest dates) and reverse them (newest first)
    final latestKeys = keys.length > limit
        ? keys.sublist(keys.length - limit).reversed
        : keys.reversed;

    return latestKeys.map((key) => box.get(key)).whereType<CheckIn>().toList();
  }
}
