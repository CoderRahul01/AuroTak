## 2024-05-22 - Hive Key Sorting Optimization
**Learning:** Hive (v2) keys are naturally sorted (lexicographically/chronologically for ISO dates). Iterating a Hive Box by index (`getAt`) respects this order, allowing O(k) retrieval of "latest" items instead of O(N log N) sorting.
**Action:** When working with Hive and time-series data, ensure keys are sortable (e.g., ISO8601) and use index-based access for range queries instead of loading/sorting all values.
