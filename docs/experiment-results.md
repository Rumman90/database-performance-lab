# Experiment Results

These are the execution plan notes captured while running the lab.

Each section keeps the same shape: query, index, before plan, after plan, and what changed. Some indexes helped a lot. Some were ignored. Both cases are recorded.

The query snippets use PostgreSQL/MySQL-style syntax where the SQL is the same. SQL Server and Oracle use the same query logic with engine-specific syntax for row limits, date functions, and plan output.

## Notes On Results

These results are tied to this schema, sample data, indexes, and Docker setup. Use them to compare plan changes before and after indexes, not to rank database engines globally.

Execution time still matters, but the plan explains the timing. The access path, join strategy, sort step, and row estimates are recorded next to the timings for that reason.

---

# User Transaction History

## Query Pattern

This query fetches the latest transactions for one user.

```sql
SELECT
    t.id,
    t.transaction_type,
    t.amount,
    t.currency,
    t.status,
    t.reference_number,
    t.created_at
FROM transactions t
JOIN wallets w ON w.id = t.wallet_id
JOIN users u ON u.id = w.user_id
WHERE u.email = 'user1000@example.com'
ORDER BY t.created_at DESC
LIMIT 20;
```

## Index Added

```sql
CREATE INDEX idx_transactions_wallet_created_at
ON transactions(wallet_id, created_at DESC);
```

## PostgreSQL

### Before Index

Execution time:

```text
79.219 ms
```

Plan highlights:

* Sequential scan on `transactions`
* Hash join between `transactions` and `wallets`
* Hash join between `wallets` and `users`
* Sort on `created_at DESC`
* Full scan of 100000 transaction rows

### After Index

Execution time:

```text
3.102 ms
```

Plan highlights:

* Index scan using `idx_transactions_wallet_created_at`
* Nested loop join
* Targeted lookup on `transactions`
* Significantly fewer rows processed

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 79.219 ms | 3.102 ms |
| Transactions access | Sequential scan | Index scan |
| Join strategy | Hash join | Nested loop |
| Sort required | Yes | Reduced by index order |

### Observation

PostgreSQL changed from a broad scan and hash join plan to a targeted index scan and nested loop plan. The query text stayed the same; the available access path changed.

The execution time improved from approximately 79 ms to 3 ms.

## MySQL

### Before Index

Execution time:

```text
2.26 ms
```

Plan highlights:

* Nested loop join
* Index lookup using `fk_wallets_user`
* Index lookup using `fk_transactions_wallet`
* No full table scan observed

### After Index

Execution time:

```text
1.90 ms
```

Plan highlights:

* Nested loop join
* Index lookup using `idx_transactions_wallet_created_at`
* Existing access path was already efficient

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 2.26 ms | 1.90 ms |
| Transactions access | Foreign key index lookup | Composite index lookup |
| Join strategy | Nested loop | Nested loop |
| Sort required | Not recorded | Not recorded |

### Observation

MySQL was already using existing indexes before the new composite index was added. The extra index only shaved off a small amount of time.

This is a good example of why checking existing indexes matters before adding another one.

## SQL Server

### Before Index

Plan highlights:

* Nested loops join
* Clustered index scan on `transactions`
* Clustered index seek on `wallets`
* Estimated rows read from `transactions`: 100000
* Sort operation required for `created_at DESC`

Metrics:

| Metric | Value |
| ------ | ----- |
| Statement cost | 8.76194 |
| Transactions access | Clustered index scan |
| Estimated rows read | 100000 |

### After Index

Plan highlights:

* Nested loops join
* Index seek using `idx_transactions_wallet_created_at`
* Clustered key lookup on `transactions`
* Estimated rows read from `transactions`: 10

Metrics:

| Metric | Value |
| ------ | ----- |
| Statement cost | 0.188999 |
| Transactions access | Index seek |
| Estimated rows read | 10 |

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Statement cost | 8.76194 | 0.188999 |
| Transactions access | Clustered index scan | Index seek |
| Estimated rows read | 100000 | 10 |
| Join strategy | Nested loops | Nested loops |

### Observation

SQL Server changed from scanning the clustered index on `transactions` to seeking through the query-specific composite index.

The estimated rows read dropped from 100000 to approximately 10, and the estimated plan cost dropped from 8.76194 to 0.188999.

## Oracle

### Before Index

Plan highlights:

* Hash join
* Table access full on `TRANSACTIONS`
* Table access full on `WALLETS`
* Index unique scan on the `USERS` email constraint
* Sort order by stopkey for `FETCH FIRST 20 ROWS ONLY`
* Dynamic statistics used

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 264 |
| Transactions access | TABLE ACCESS FULL |
| Estimated transaction rows | 87289 |
| Join strategy | HASH JOIN |

### After Index

Plan highlights:

* Nested loops
* Index range scan using `IDX_TRANSACTIONS_WALLET_CREATED_AT`
* Table access by index rowid batched on `TRANSACTIONS`
* Sort order by stopkey
* Index unique scan on the `USERS` email constraint

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 37 |
| Transactions access | INDEX RANGE SCAN |
| Estimated transaction rows | 10 |
| Join strategy | NESTED LOOPS |

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Plan cost | 264 | 37 |
| Transactions access | TABLE ACCESS FULL | INDEX RANGE SCAN |
| Estimated transaction rows | 87289 | 10 |
| Join strategy | HASH JOIN | NESTED LOOPS |

### Observation

Oracle changed from a full scan and hash join plan to an index range scan and nested loops plan after the composite index became available.

The estimated transaction rows dropped from 87289 to 10, and the plan cost dropped from 264 to 37.

## Cross-Database Summary

| Database | Before | After | Key Change |
| -------- | ------ | ----- | ---------- |
| PostgreSQL | 79.219 ms | 3.102 ms | Sequential scan -> index scan |
| MySQL | 2.26 ms | 1.90 ms | Existing indexes were already effective |
| SQL Server | Cost 8.76194 | Cost 0.188999 | Clustered index scan -> index seek |
| Oracle | Cost 264 | Cost 37 | Table access full -> index range scan |

## Query Lesson

The same composite index did not have the same impact everywhere.

PostgreSQL, SQL Server, and Oracle changed plan shape because the new index gave them a targeted path into `transactions`.

MySQL improved less because the existing foreign-key indexes were already giving it a targeted lookup path.

---

# Merchant Payment Report

## Query Pattern

This query totals successful payments by merchant and returns the largest totals.

```sql
SELECT
    m.merchant_name,
    m.category,
    COUNT(p.id) AS total_payments,
    SUM(p.amount) AS total_amount
FROM payments p
JOIN merchants m ON m.id = p.merchant_id
WHERE p.status = 'SUCCESS'
GROUP BY m.merchant_name, m.category
ORDER BY total_amount DESC
LIMIT 10;
```

## Index Added

```sql
CREATE INDEX idx_payments_status_merchant
ON payments(status, merchant_id);
```

## PostgreSQL

### Before Index

Execution time:

```text
124.242 ms
```

Plan highlights:

* Sequential scan on `payments`
* Hash join with `merchants`
* Group aggregate
* Sort before aggregation
* Rows matched from `payments`: 45000
* Rows removed by filter: 5000

### After Index

Execution time:

```text
32.343 ms
```

Plan highlights:

* Sequential scan on `payments`
* Hash join with `merchants`
* Hash aggregate
* Top-N heapsort for final ordering
* Rows matched from `payments`: 45000
* Rows removed by filter: 5000

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 124.242 ms | 32.343 ms |
| Payments access | Sequential scan | Sequential scan |
| Join strategy | Hash join | Hash join |
| Aggregation strategy | Group aggregate | Hash aggregate |
| Rows matched | 45000 | 45000 |

### Observation

PostgreSQL did not use `idx_payments_status_merchant`. The `status = 'SUCCESS'` predicate matched about 90 percent of the payments table, so the index did not cut down enough rows to be worth using.

The improvement came from the aggregation step changing from group aggregate to hash aggregate, not from index access.

## MySQL

### Before Index

Execution time:

```text
238 ms
```

Plan highlights:

* Table scan on `payments`
* Rows scanned from `payments`: 50000
* Rows matched: 45000
* Nested loop join with `merchants`
* Single-row index lookup on `merchants`
* Aggregate using temporary table
* Sort on `total_amount DESC`

### After Index

Execution time:

```text
84.4 ms
```

Plan highlights:

* Table scan on `merchants`
* Index lookup on `payments` using `idx_payments_status_merchant`
* Lookup condition: `status = 'SUCCESS'` and `merchant_id = m.id`
* Around 90 payment rows matched per merchant
* Aggregate using temporary table
* Sort on `total_amount DESC`

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 238 ms | 84.4 ms |
| Payments access | Table scan | Composite index lookup |
| Join order | Payments first | Merchants first |
| Join strategy | Nested loop | Nested loop |
| Sort required | Yes | Yes |

### Observation

MySQL changed its join order after the composite index was added. Before indexing, it scanned `payments` and filtered by status. After indexing, it scanned the smaller `merchants` table first and used `idx_payments_status_merchant` to find successful payments for each merchant.

The execution time improved from approximately 238 ms to 84 ms.

## SQL Server

### Before Index

Plan highlights:

* Clustered index scan on `payments`
* Estimated rows read from `payments`: 50000
* Filter applied on `status = 'SUCCESS'`
* Merge join between `payments` and `merchants`
* Hash match aggregate
* Stream aggregate
* Sort on `total_amount DESC`

Metrics:

| Metric | Value |
| ------ | ----- |
| Statement cost | 0.922272 |
| Payments access | Clustered index scan |
| Estimated rows read | 50000 |
| Join strategy | Merge join |

### After Index

Plan highlights:

* Clustered index scan on `payments`
* Estimated rows read from `payments`: 50000
* Filter applied on `status = 'SUCCESS'`
* Merge join between `payments` and `merchants`
* Hash match aggregate
* Stream aggregate
* Sort on `total_amount DESC`

Metrics:

| Metric | Value |
| ------ | ----- |
| Statement cost | 0.922272 |
| Payments access | Clustered index scan |
| Estimated rows read | 50000 |
| Join strategy | Merge join |

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Statement cost | 0.922272 | 0.922272 |
| Payments access | Clustered index scan | Clustered index scan |
| Estimated rows read | 50000 | 50000 |
| Join strategy | Merge join | Merge join |

### Observation

SQL Server did not use the composite index for this query scenario. The optimizer continued to scan the `payments` table because approximately 45000 out of 50000 rows matched `status = 'SUCCESS'`.

For this data distribution, scanning the clustered index was cheaper than using the new nonclustered index.

## Oracle

### Before Index

Plan highlights:

* Table access full on `PAYMENTS`
* Table access full on `MERCHANTS`
* Hash join
* Hash group by
* Sort order by stopkey
* Dynamic statistics used

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 144 |
| Payments access | TABLE ACCESS FULL |
| Estimated payment rows | 41467 |
| Join strategy | HASH JOIN |
| Aggregation strategy | HASH GROUP BY |

### After Index

Plan highlights:

* Table access full on `PAYMENTS`
* Table access full on `MERCHANTS`
* Hash join
* Hash group by
* Sort order by stopkey
* Same plan hash value as before

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 144 |
| Payments access | TABLE ACCESS FULL |
| Estimated payment rows | 45000 |
| Join strategy | HASH JOIN |
| Aggregation strategy | HASH GROUP BY |

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Plan cost | 144 | 144 |
| Payments access | TABLE ACCESS FULL | TABLE ACCESS FULL |
| Estimated payment rows | 41467 | 45000 |
| Join strategy | HASH JOIN | HASH JOIN |
| Aggregation strategy | HASH GROUP BY | HASH GROUP BY |

### Observation

Oracle did not use the composite index for this query scenario. The plan hash value remained the same before and after the index was added.

As with PostgreSQL and SQL Server, the `status = 'SUCCESS'` predicate matched most rows in the table. The optimizer selected a full table scan because the index did not reduce enough work.

## Cross-Database Summary

| Database | Before | After | Key Change |
| -------- | ------ | ----- | ---------- |
| PostgreSQL | 124.242 ms | 32.343 ms | Group aggregate -> hash aggregate; index not used |
| MySQL | 238 ms | 84.4 ms | Payments scan -> merchant-first index lookups |
| SQL Server | Cost 0.922272 | Cost 0.922272 | Plan unchanged; index not used |
| Oracle | Cost 144 | Cost 144 | Plan unchanged; index not used |

## Query Lesson

This query is a reminder that an index only helps when it removes enough work.

The `status = 'SUCCESS'` predicate matched most rows in `payments`. PostgreSQL, SQL Server, and Oracle kept scanning. MySQL used the index differently by starting from the smaller `merchants` table and looking up matching payments.

---

# Audit Log Search

## Query Pattern

This query searches audit records by entity and action, then returns the newest matches.

```sql
SELECT
    id,
    entity_name,
    entity_id,
    action,
    performed_by,
    created_at
FROM audit_logs
WHERE entity_name = 'TRANSACTION'
AND action = 'STATUS_CHANGED'
ORDER BY created_at DESC
LIMIT 50;
```

## Index Added

```sql
CREATE INDEX idx_audit_logs_entity_action_created_at
ON audit_logs(entity_name, action, created_at DESC);
```

## PostgreSQL

### Before Index

Execution time:

```text
5.771 ms
```

Plan highlights:

* Sequential scan on `audit_logs`
* Rows returned after filter: 8334
* Rows removed by filter: 91666
* Sort on `created_at DESC`
* Sort method: top-N heapsort

### After Index

Execution time:

```text
0.082 ms
```

Plan highlights:

* Index scan using `idx_audit_logs_entity_action_created_at`
* Index condition on `entity_name` and `action`
* Returned the first 50 rows directly from the ordered index
* No separate sort operation

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 5.771 ms | 0.082 ms |
| Audit log access | Sequential scan | Index scan |
| Rows filtered | 91666 | Not required |
| Sort required | Yes | No |

### Observation

PostgreSQL used the composite index both for filtering and ordering. The query no longer needed to scan the full table or sort the matching rows.

## MySQL

### Before Index

Execution time:

```text
21.2 ms
```

Plan highlights:

* Table scan on `audit_logs`
* Rows scanned: 100000
* Rows returned after filter: 8334
* Sort on `created_at DESC`
* Limit applied after sorting

### After Index

Execution time:

```text
0.122 ms
```

Plan highlights:

* Index lookup using `idx_audit_logs_entity_action_created_at`
* Lookup condition on `entity_name` and `action`
* Returned 50 rows directly from the index
* No separate sort operation shown

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 21.2 ms | 0.122 ms |
| Audit log access | Table scan | Composite index lookup |
| Rows scanned | 100000 | 50 returned from index lookup |
| Sort required | Yes | No |

### Observation

MySQL used the composite index to satisfy the equality filters and the descending date order. The plan changed from a full table scan plus sort to a direct index lookup.

## SQL Server

### Before Index

Execution metrics:

| Metric | Value |
| ------ | ----- |
| CPU time | 20 ms |
| Elapsed time | 20 ms |
| Logical reads | 1070 |

Plan highlights:

* Clustered index scan on `audit_logs`
* Rows returned after filter: 8334
* Top-N sort on `created_at DESC`
* Estimated subtree cost: 1.9154458

### After Index

Execution metrics:

| Metric | Value |
| ------ | ----- |
| CPU time | 15 ms |
| Elapsed time | 17 ms |
| Logical reads | 314 |

Plan highlights:

* Index seek using `idx_audit_logs_entity_action_created_at`
* Nested loops with clustered index lookup for remaining columns
* Top operator returned 50 rows
* No separate sort operator
* Estimated subtree cost: 0.16709608

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Elapsed time | 20 ms | 17 ms |
| Logical reads | 1070 | 314 |
| Audit log access | Clustered index scan | Index seek |
| Sort required | Yes | No |
| Estimated subtree cost | 1.9154458 | 0.16709608 |

### Observation

SQL Server used the composite index for the equality predicates and ordered retrieval. The index reduced logical reads and removed the explicit sort, but the plan still performed clustered index lookups because the selected columns were not fully covered by the nonclustered index.

## Oracle

### Before Index

Plan highlights:

* Table access full on `AUDIT_LOGS`
* Sort order by stopkey
* Dynamic statistics used
* Plan hash value: 3751318914

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 617 |
| Audit log access | TABLE ACCESS FULL |
| Estimated matching rows | 6969 |
| Sort required | Yes |

### After Index

Plan highlights:

* Index range scan using `IDX_AUDIT_LOGS_ENTITY_ACTION_CREATED_AT`
* Table access by index rowid on `AUDIT_LOGS`
* Count stopkey for the first 50 rows
* Plan hash value: 2399998507

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 54 |
| Audit log access | INDEX RANGE SCAN |
| Estimated matching rows | 8333 |
| Sort required | No separate sort operation |

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Plan cost | 617 | 54 |
| Audit log access | TABLE ACCESS FULL | INDEX RANGE SCAN |
| Sort required | Yes | No separate sort |
| Plan hash value | 3751318914 | 2399998507 |

### Observation

Oracle changed from a full table scan and stopkey sort to an index range scan. The composite index matched the filter columns and the requested descending order.

## Cross-Database Summary

| Database | Before | After | Key Change |
| -------- | ------ | ----- | ---------- |
| PostgreSQL | 5.771 ms | 0.082 ms | Sequential scan plus sort -> ordered index scan |
| MySQL | 21.2 ms | 0.122 ms | Table scan plus sort -> composite index lookup |
| SQL Server | 20 ms | 7 ms | Clustered index scan plus sort -> index seek plus key lookup |
| Oracle | Cost 617 | Cost 54 | Table access full plus sort -> index range scan |

## Query Lesson

This query is a strong fit for a composite index because it has equality filters followed by an order-by column:

```text
(entity_name, action, created_at DESC)
```

All four engines used the index. It reduced scan work and avoided a separate sort.

---

# Wallet Balance Lookup

## Query Pattern

This query performs a point lookup by wallet number.

```sql
SELECT
    w.id,
    w.wallet_number,
    w.balance,
    w.currency,
    w.status
FROM wallets w
WHERE w.wallet_number = 'WALLET-1000';
```

## Index State

No query-specific index was added for this query.

The `wallet_number` column already has a `UNIQUE` constraint in every schema. Each database creates an index to enforce that constraint, and the optimizer can use that index for the point lookup.

## PostgreSQL

### Plan

Execution time:

```text
0.480 ms
```

Plan highlights:

* Index scan using `wallets_wallet_number_key`
* Index condition on `wallet_number`
* Returned one row

### Result

| Metric | Value |
| ------ | ----- |
| Execution time | 0.480 ms |
| Wallet access | Unique index scan |
| Rows returned | 1 |
| Extra index needed | No |

## MySQL

### Plan

Execution time:

```text
0.318 ms
```

Plan highlights:

* Row fetched through the unique constraint index
* Returned one row before execution
* No table scan

### Result

| Metric | Value |
| ------ | ----- |
| Execution time | 0.318 ms |
| Wallet access | Unique index lookup |
| Rows returned | 1 |
| Extra index needed | No |

## SQL Server

### Plan

Execution metrics:

| Metric | Value |
| ------ | ----- |
| Elapsed time | 1 ms |
| Logical reads | 4 |
| Estimated subtree cost | 0.0065703802 |

Plan highlights:

* Index seek using the unique wallet-number index
* Clustered index seek for remaining selected columns
* Returned one row

### Result

| Metric | Value |
| ------ | ----- |
| Wallet access | Unique index seek |
| Lookup required | Yes |
| Rows returned | 1 |
| Extra index needed | No |

## Oracle

### Plan

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 1 |
| Wallet access | INDEX UNIQUE SCAN |
| Rows estimated | 1 |

Plan highlights:

* Index unique scan using the wallet-number unique constraint index
* Table access by index rowid for selected columns
* Returned one row

### Result

| Metric | Value |
| ------ | ----- |
| Wallet access | Unique index scan |
| Rows estimated | 1 |
| Extra index needed | No |

## Cross-Database Summary

| Database | Access Pattern | Key Change |
| -------- | -------------- | ---------- |
| PostgreSQL | Unique index scan | Constraint index already supports lookup |
| MySQL | Unique index lookup | Constraint index already supports lookup |
| SQL Server | Unique index seek plus clustered lookup | Constraint index already supports lookup |
| Oracle | Index unique scan | Constraint index already supports lookup |

## Query Lesson

This query shows that some access paths already come from schema constraints.

Adding another index on `wallet_number` would duplicate the access path created by the `UNIQUE` constraint.

---

# Daily Transaction Volume

## Query Pattern

This query filters recent transactions, groups them by date, and sums count and amount.

```sql
SELECT
    DATE(t.created_at) AS transaction_date,
    COUNT(*) AS total_transactions,
    SUM(t.amount) AS total_amount
FROM transactions t
WHERE t.created_at >= NOW() - INTERVAL '30 days'
GROUP BY DATE(t.created_at)
ORDER BY transaction_date DESC;
```

The same query logic is used in each engine, but the date expression changes by database.

## Index Added

```sql
CREATE INDEX idx_transactions_created_at
ON transactions(created_at);
```

## PostgreSQL

### Before Index

Execution time:

```text
18.404 ms
```

Plan highlights:

* Sequential scan on `transactions`
* Rows returned after filter: 8071
* Rows removed by filter: 91929
* Hash aggregate by transaction date
* Sort on transaction date descending

### After Index

Execution time:

```text
2.831 ms
```

Plan highlights:

* Bitmap index scan using `idx_transactions_created_at`
* Bitmap heap scan on `transactions`
* Rows returned after filter: 8071
* Hash aggregate by transaction date
* Sort on transaction date descending

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 18.404 ms | 2.831 ms |
| Transactions access | Sequential scan | Bitmap index scan plus bitmap heap scan |
| Rows filtered out | 91929 | Not scanned through full table |
| Aggregation strategy | Hash aggregate | Hash aggregate |
| Sort required | Yes | Yes |

### Observation

PostgreSQL used the `created_at` index to reduce the date-range scan. The query still had to aggregate and order the grouped result, but the scan work dropped.

## MySQL

### Before Index

Execution time:

```text
34.6 ms
```

Plan highlights:

* Table scan on `transactions`
* Rows scanned: 100000
* Rows returned after filter: 8180
* Aggregate using temporary table
* Sort on transaction date descending

### After Index

Execution time:

```text
11.5 ms
```

Plan highlights:

* Index range scan using `idx_transactions_created_at`
* Rows returned after filter: 8180
* Aggregate using temporary table
* Sort on transaction date descending

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 34.6 ms | 11.5 ms |
| Transactions access | Table scan | Index range scan |
| Rows scanned | 100000 | 8180 matching rows |
| Aggregation strategy | Temporary table | Temporary table |
| Sort required | Yes | Yes |

### Observation

MySQL used the `created_at` index for the range predicate. It read fewer rows before aggregation, but still needed temporary aggregation and sorting for the grouped result.

## SQL Server

### Before Index

Execution metrics:

| Metric | Value |
| ------ | ----- |
| Elapsed time | 19 ms |
| Logical reads on transactions | 1286 |
| Estimated subtree cost | 1.1779388 |

Plan highlights:

* Clustered index scan on `transactions`
* Filter on `created_at`
* Hash match aggregate
* Sort on transaction date descending

### After Index

Execution metrics:

| Metric | Value |
| ------ | ----- |
| Elapsed time | 11 ms |
| Logical reads on transactions | 1286 |
| Estimated subtree cost | 1.1870905 |

Plan highlights:

* Clustered index scan on `transactions`
* Filter on `created_at`
* Hash match aggregate
* Sort on transaction date descending
* `idx_transactions_created_at` was not selected

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Elapsed time | 19 ms | 11 ms |
| Logical reads | 1286 | 1286 |
| Transactions access | Clustered index scan | Clustered index scan |
| Estimated subtree cost | 1.1779388 | 1.1870905 |
| Index used | No | No |

### Observation

SQL Server did not use the `created_at` index. The query still needed `amount` for aggregation and touched enough rows that the optimizer kept the clustered index scan.

## Oracle

### Before Index

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 243 |
| Transactions access | TABLE ACCESS FULL |
| Estimated rows | 6728 |
| Aggregation strategy | HASH GROUP BY |
| Sort required | Yes |

Plan highlights:

* Table access full on `TRANSACTIONS`
* Hash group by
* Sort order by transaction date
* Dynamic statistics used

### After Index

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 244 |
| Transactions access | TABLE ACCESS FULL |
| Estimated rows | 5000 |
| Aggregation strategy | HASH GROUP BY |
| Sort required | Yes |

Plan highlights:

* Table access full on `TRANSACTIONS`
* Hash group by
* Sort order by transaction date
* `idx_transactions_created_at` was not selected
* SQL analysis reported that the timestamp expression precluded use as an index range key

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Plan cost | 243 | 244 |
| Transactions access | TABLE ACCESS FULL | TABLE ACCESS FULL |
| Aggregation strategy | HASH GROUP BY | HASH GROUP BY |
| Index used | No | No |

### Observation

Oracle did not use the `created_at` index for this query shape. The plan note indicates the timestamp expression prevented simple index range access.

## Cross-Database Summary

| Database | Before | After | Key Change |
| -------- | ------ | ----- | ---------- |
| PostgreSQL | 18.404 ms | 2.831 ms | Sequential scan -> bitmap index scan |
| MySQL | 34.6 ms | 11.5 ms | Table scan -> index range scan |
| SQL Server | 19 ms | 11 ms | Plan shape unchanged; index not used |
| Oracle | Cost 243 | Cost 244 | Plan shape unchanged; index not used |

## Query Lesson

Date-range indexes help when the optimizer can use them to cut down the scan.

PostgreSQL and MySQL used the `created_at` index. SQL Server and Oracle kept scans: in SQL Server, scanning was still competitive for this query; in Oracle, the predicate shape limited index use.

---

# Ledger Reconciliation

## Query Pattern

This query compares transaction amounts with their ledger entry amounts.

```sql
SELECT
    t.id AS transaction_id,
    t.reference_number,
    t.amount AS transaction_amount,
    SUM(le.amount) AS ledger_amount
FROM transactions t
JOIN ledger_entries le ON le.transaction_id = t.id
WHERE t.status = 'SUCCESS'
GROUP BY t.id, t.reference_number, t.amount
HAVING t.amount <> SUM(le.amount);
```

## Index Added

```sql
CREATE INDEX idx_ledger_entries_transaction_id
ON ledger_entries(transaction_id);
```

## PostgreSQL

### Before Index

Execution time:

```text
146.184 ms
```

Plan highlights:

* Sequential scan on `ledger_entries`
* Sequential scan on `transactions`
* Hash join on `transaction_id`
* Hash aggregate
* Rows removed by final reconciliation filter: 90000
* Hash aggregate spilled to disk

### After Index

Execution time:

```text
69.984 ms
```

Plan highlights:

* Index scan on `transactions_pkey`
* Index scan using `idx_ledger_entries_transaction_id`
* Merge join on transaction id
* Group aggregate
* Rows removed by final reconciliation filter: 90000

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 146.184 ms | 69.984 ms |
| Ledger access | Sequential scan | Index scan |
| Join strategy | Hash join | Merge join |
| Aggregation strategy | Hash aggregate | Group aggregate |
| Rows returned | 0 | 0 |

### Observation

PostgreSQL used the ledger index to process rows in transaction-id order. That enabled a merge join and group aggregate plan, cutting the runtime by more than half.

## MySQL

### Before Index

Execution time:

```text
336 ms
```

Plan highlights:

* Table scan on `transactions`
* Filter on `status = 'SUCCESS'`
* Index lookup on `ledger_entries` using `fk_ledger_entries_transaction`
* Nested loop join
* Aggregate using temporary table
* Rows returned after reconciliation filter: 0

### After Index

Execution time:

```text
246 ms
```

Plan highlights:

* Table scan on `transactions`
* Filter on `status = 'SUCCESS'`
* Index lookup on `ledger_entries` using `idx_ledger_entries_transaction_id`
* Nested loop join
* Aggregate using temporary table
* Rows returned after reconciliation filter: 0

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Execution time | 336 ms | 246 ms |
| Ledger access | Existing FK index lookup | Explicit index lookup |
| Join strategy | Nested loop | Nested loop |
| Aggregation strategy | Temporary table | Temporary table |
| Rows returned | 0 | 0 |

### Observation

MySQL already had an existing foreign-key index that the optimizer could use. The explicit index changed the index name in the plan, but not the basic plan shape.

## SQL Server

### Before Index

Execution metrics:

| Metric | Value |
| ------ | ----- |
| Elapsed time | 137 ms |
| Transactions logical reads | 1286 |
| Ledger logical reads | 715 |
| Estimated subtree cost | 9.9372091 |

Plan highlights:

* Clustered index scan on `transactions`
* Clustered index scan on `ledger_entries`
* Sort on `ledger_entries.transaction_id`
* Merge join
* Stream aggregate
* Rows returned after reconciliation filter: 0

### After Index

Execution metrics:

| Metric | Value |
| ------ | ----- |
| Elapsed time | 125 ms |
| Transactions logical reads | 1286 |
| Ledger logical reads | 715 |
| Estimated subtree cost | 9.9372091 |

Plan highlights:

* Clustered index scan on `transactions`
* Clustered index scan on `ledger_entries`
* Sort on `ledger_entries.transaction_id`
* Merge join
* Stream aggregate
* `idx_ledger_entries_transaction_id` was not selected

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Elapsed time | 137 ms | 125 ms |
| Ledger access | Clustered index scan | Clustered index scan |
| Join strategy | Merge join | Merge join |
| Estimated subtree cost | 9.9372091 | 9.9372091 |
| Index used | No | No |

### Observation

SQL Server did not use the new ledger index. The optimizer kept the scan-and-sort plan because the query touches most successful transactions and most ledger rows.

## Oracle

### Before Index

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 911 |
| Ledger access | TABLE ACCESS FULL |
| Transactions access | TABLE ACCESS FULL |
| Join strategy | HASH JOIN |
| Aggregation strategy | HASH GROUP BY |

Plan highlights:

* Table access full on `LEDGER_ENTRIES`
* Table access full on `TRANSACTIONS`
* Hash join
* Hash group by

### After Index

Metrics:

| Metric | Value |
| ------ | ----- |
| Plan cost | 1573 |
| Ledger access | TABLE ACCESS FULL |
| Transactions access | TABLE ACCESS FULL |
| Join strategy | HASH JOIN |
| Aggregation strategy | HASH GROUP BY |

Plan highlights:

* Table access full on `LEDGER_ENTRIES`
* Table access full on `TRANSACTIONS`
* Hash join
* Hash group by
* `idx_ledger_entries_transaction_id` was not selected

### Result

| Metric | Before Index | After Index |
| ------ | ------------ | ----------- |
| Plan cost | 911 | 1573 |
| Ledger access | TABLE ACCESS FULL | TABLE ACCESS FULL |
| Transactions access | TABLE ACCESS FULL | TABLE ACCESS FULL |
| Join strategy | HASH JOIN | HASH JOIN |
| Index used | No | No |

### Observation

Oracle did not use the ledger index. The join touches a large portion of both tables, so the optimizer kept full scans and a hash join.

## Cross-Database Summary

| Database | Before | After | Key Change |
| -------- | ------ | ----- | ---------- |
| PostgreSQL | 146.184 ms | 69.984 ms | Hash join -> merge join using ledger index |
| MySQL | 336 ms | 246 ms | Existing FK index lookup -> explicit index lookup |
| SQL Server | 137 ms | 125 ms | Plan shape unchanged; index not used |
| Oracle | Cost 911 | Cost 1573 | Plan shape unchanged; index not used |

## Query Lesson

Join indexes help most when they reduce lookup cost or provide ordering that the join or aggregation can reuse.

PostgreSQL benefited because the new ledger index enabled an ordered merge-join style plan. MySQL already had an equivalent foreign-key index. SQL Server and Oracle continued to prefer scanning large portions of both tables.

---

# Key Lessons

The same schema and similar query shapes can still produce different plans across engines.

Adding an index does not guarantee the same result everywhere. In these runs, index impact depended on:

* Existing indexes
* Predicate selectivity
* Data distribution
* Statistics quality
* Join order
* Aggregation strategy
* Engine-specific optimizer behavior

The timings are easier to trust when the plan explains where the work went.
