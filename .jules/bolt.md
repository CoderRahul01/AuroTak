# Bolt's Journal

## 2024-05-22 - [Project Init]
**Learning:** Initialized Bolt's journal.
**Action:** Look for performance optimizations in Flutter code.

## 2024-05-22 - [Hive Caching]
**Learning:** Hive `box.values.toList()` creates a new list, and sorting it is O(N log N). Doing this in a `build` method (or frequently) causes UI stutter. Caching the sorted list in a Singleton Service reduces this to O(1) for reads.
**Action:** Always verify if data access in `build` methods involves hidden expensive operations like sorting or copying large lists. Use a caching layer or Service with state.
