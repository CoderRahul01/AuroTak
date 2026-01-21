## 2024-05-22 - Optimizing Hive Data Loading
**Learning:** Loading and sorting all objects from a Hive box synchronously in `build` is a performance bottleneck.
**Action:** Sort keys first (much smaller), take the subset needed, and then load only those objects. Also, move data fetching out of `build` using `FutureBuilder` or `initState`.
