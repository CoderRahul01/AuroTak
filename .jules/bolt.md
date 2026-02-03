## 2024-10-24 - Hive Key Sorting Optimization
**Learning:** In Hive, if keys are sortable strings (like ISO8601 dates), sorting `box.keys` and then mapping to values is potentially more efficient than `box.values.toList().sort()` because it avoids creating a list of full objects just for sorting purposes, especially if objects are heavy.
**Action:** Apply this pattern when querying Hive boxes where keys are naturally sorted and the dataset might be large.
