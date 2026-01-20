# Bolt's Journal

## 2024-05-22 - Synchronous Hive Fetch in Build Method
**Learning:** Found data fetching and sorting logic (O(N log N)) directly inside the `build` method of a widget. This causes expensive recalculations on every frame or rebuild, leading to UI jank.
**Action:** Always move data fetching to `initState` (for one-time fetch) or use `FutureBuilder`/`StreamBuilder`. For sync Hive data, `initState` is preferred to cache the result if it doesn't need to be reactive to external changes immediately.
