## 2024-05-22 - Hive Key Optimization
**Learning:** For Hive boxes where keys effectively represent the sort order (e.g. "YYYY-MM-DD" strings), fetching and sorting keys is more memory efficient than loading and sorting all value objects.
**Action:** When optimizing Hive queries, check if the key schema allows for key-only sorting before fetching values. Always verify the key generation strategy (e.g. `box.put(stringKey, val)` vs `box.add(val)`).
