## 2026-01-23 - [Hive Key Sorting Optimization]
**Learning:** In Hive, `box.values.toList().sort(...)` forces deserialization of all objects (for non-lazy boxes) and sorting in memory. If keys are sortable (e.g., ISO dates), sorting keys and then fetching only required values is significantly more efficient.
**Action:** Always check if Hive keys can be used for sorting/filtering before fetching values.
