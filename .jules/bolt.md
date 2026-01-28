## 2024-05-23 - Hive Key Sorting Optimization
**Learning:** Sorting large Hive boxes by value properties requires loading all objects into memory. If keys are sortable (e.g. ISO dates), sorting keys is significantly faster and uses less memory.
**Action:** Check if Hive keys can be used for sorting before fetching values.
