# MySQL

MySQL 8.x version of the lab.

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
ANALYZE TABLE users;
ANALYZE TABLE wallets;
ANALYZE TABLE transactions;
ANALYZE TABLE ledger_entries;
ANALYZE TABLE payments;
ANALYZE TABLE audit_logs;
```

MySQL often already has usable indexes because InnoDB creates supporting indexes for foreign key constraints when needed. That is why some new indexes only produce a small change in the plan.

Then run the same query file again and compare the plans.

## Useful Commands

```sql
SHOW INDEXES FROM transactions;
```

```sql
EXPLAIN ANALYZE
SELECT *
FROM transactions
LIMIT 10;
```
