## 2025-05-22 - Hive Sorting Performance
**Learning:** `box.values.toList().sort()` forces deserialization of ALL objects in a Hive box, which is expensive in both memory and CPU.
**Action:** If keys are comparable (e.g., date strings), use `box.keys.toList()` (sorting strings/primitives is faster) then fetch only required items with `box.get()`. This reduces deserialization overhead significantly, especially for large datasets where we only need a few recent items.
