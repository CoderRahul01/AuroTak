import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:myapp/data/models/check_in.dart';

class HiveService {
  static const String _checkInBoxName = 'checkIns';

  // Singleton pattern to ensure only one instance and shared cache
  static final HiveService _instance = HiveService._internal();

  factory HiveService() {
    return _instance;
  }

  HiveService._internal();

  // In-memory cache for sorted check-ins to avoid O(N log N) sort on every read
  List<CheckIn>? _latestCheckInsCache;

  @visibleForTesting
  void clearCache() {
    _latestCheckInsCache = null;
  }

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

    // Invalidate cache when new data is added
    _latestCheckInsCache = null;
  }

  CheckIn? getCheckInForDate(DateTime date) {
    final box = _checkInBox;
    return box.get(date.toIso8601String().substring(0, 10));
  }

  /// Returns all check-ins sorted by date (descending).
  /// Uses an in-memory cache to improve performance.
  List<CheckIn> getAllCheckIns() {
    // Return cached sorted list if available
    if (_latestCheckInsCache != null) {
      return _latestCheckInsCache!;
    }

    final box = _checkInBox;
    // Sort logic moved here and cached
    final allCheckIns = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    _latestCheckInsCache = allCheckIns;
    return allCheckIns;
  }

  List<CheckIn> getLatestCheckIns(int limit) {
    // Use the cached getAllCheckIns method
    final allCheckIns = getAllCheckIns();
    return allCheckIns.take(limit).toList();
  }
}
