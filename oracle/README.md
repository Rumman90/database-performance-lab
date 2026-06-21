# Oracle

Oracle Database Free 23c version of the lab.

## Files

| File | What it does |
| ---- | ------------ |
| `init.sql` | Creates the `performance_lab` schema and tables |
| `seed.sql` | Loads sample fintech data |
| `performance-queries.sql` | Runs the six query scenarios with `EXPLAIN PLAN` |
| `indexes.sql` | Adds the indexes tested after the first plan capture and gathers schema stats |

## Run Notes

Run `performance-queries.sql` before adding indexes. After `indexes.sql`, gather optimizer statistics and run the same queries again.

```sql
BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS('PERFORMANCE_LAB');
END;
/
```

Oracle plans in this lab are read through `DBMS_XPLAN.DISPLAY`.

## Useful Commands

```sql
SELECT table_name
FROM user_tables;
```

```sql
EXPLAIN PLAN FOR
SELECT *
FROM transactions;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
```
