# PostgreSQL

PostgreSQL 16 version of the lab.

## Files

| File | What it does |
| ---- | ------------ |
| `init.sql` | Creates the schema |
| `seed.sql` | Loads sample fintech data |
| `performance-queries.sql` | Runs the six query scenarios with `EXPLAIN ANALYZE` |
| `indexes.sql` | Adds the indexes tested after the first plan capture |

## Run Notes

Run `performance-queries.sql` before `indexes.sql` to capture the baseline plans. After adding indexes, run:

```sql
ANALYZE;
```

Then run the same query file again and compare the plans.

PostgreSQL does not automatically create indexes for foreign keys, so some joins change noticeably after the explicit indexes are added.
