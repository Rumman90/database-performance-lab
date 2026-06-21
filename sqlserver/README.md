# SQL Server

SQL Server 2022 Express version of the lab.

## Files

| File | What it does |
| ---- | ------------ |
| `init.sql` | Creates the `performance_lab` database and schema |
| `seed.sql` | Loads sample fintech data |
| `performance-queries.sql` | Runs the six query scenarios with statistics enabled |
| `indexes.sql` | Adds the indexes tested after the first plan capture |

The container uses `docker/sqlserver/entrypoint.sh` because the official SQL Server image does not automatically run scripts from an init directory the same way PostgreSQL and MySQL do.

## Run Notes

Run `performance-queries.sql` before adding indexes. After `indexes.sql`, refresh database statistics and run the same queries again.

```sql
UPDATE STATISTICS users;
UPDATE STATISTICS wallets;
UPDATE STATISTICS transactions;
UPDATE STATISTICS ledger_entries;
UPDATE STATISTICS payments;
UPDATE STATISTICS audit_logs;
```

SQL Server plans in this lab are captured with `STATISTICS IO`, `STATISTICS TIME`, and textual profile output.

## Useful Commands

```sql
SELECT
    i.name,
    OBJECT_NAME(i.object_id) AS table_name
FROM sys.indexes i
WHERE i.type > 0;
```

```sql
UPDATE STATISTICS transactions;
```
