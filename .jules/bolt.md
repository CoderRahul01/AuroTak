## 2024-10-27 - Hive Key-Based Sorting
**Learning:** When using Hive, if keys effectively represent the sort order (e.g., "YYYY-MM-DD" strings), fetching and sorting keys is significantly more memory-efficient than loading and sorting all value objects.
**Action:** Always check if Hive keys can be used for filtering/sorting before loading values. Use `box.keys` and `box.get(key)` instead of `box.values.toList()`.
