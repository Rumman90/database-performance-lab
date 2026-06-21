# Engine Comparison

PostgreSQL, MySQL, SQL Server, and Oracle are run against the same fintech schema and comparable query scenarios.

This page is the short version of the results. The detailed plan notes are in [experiment-results.md](experiment-results.md).

## Databases

| Database   | Version  |
| ---------- | -------- |
| PostgreSQL | 16       |
| MySQL      | 8        |
| SQL Server | 2022     |
| Oracle     | 23c Free |

---

## Query Optimizer

### PostgreSQL

* Cost-based optimizer
* Relies heavily on statistics
* Uses EXPLAIN ANALYZE for detailed execution information
* Strong support for parallel execution

### MySQL

* Cost-based optimizer
* Simpler execution plans compared to PostgreSQL
* EXPLAIN ANALYZE available in MySQL 8
* Commonly uses nested loop joins

### SQL Server

* Cost-based optimizer
* Provides estimated and actual execution plans
* Strong cardinality estimation features
* Extensive optimizer diagnostics

### Oracle

* Cost-based optimizer
* Extensive statistics framework
* Mature execution plan tooling
* Strong enterprise tuning capabilities

---

## Statistics Management

### PostgreSQL

```sql
ANALYZE;
```

### MySQL

```sql
ANALYZE TABLE table_name;
```

### SQL Server

```sql
UPDATE STATISTICS table_name;
```

### Oracle

```sql
BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS('PERFORMANCE_LAB');
END;
/
```

---

## Execution Plan Tools

### PostgreSQL

```sql
EXPLAIN ANALYZE
```

### MySQL

```sql
EXPLAIN ANALYZE
```

### SQL Server

* Estimated Execution Plan
* Actual Execution Plan
* STATISTICS IO
* STATISTICS TIME

### Oracle

```sql
EXPLAIN PLAN
```

```sql
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
```

---

## Access Patterns

The plans use different names for similar ideas:

* Sequential Scan
* Index Scan
* Bitmap Scan
* Index Seek
* Full Table Scan
* Range Scan

---

## Join Strategies

The join strategy matters as much as the index choice:

* Nested Loop Join
* Hash Join
* Merge Join

Not every database chooses the same strategy for the same query.

---

## Aggregation

For reports and reconciliation queries, the aggregation step is often where the cost shows up:

* GROUP BY performance
* Aggregation execution plans
* Memory usage
* Sort operations

---

## Query Scenarios

The following query scenarios are tested across all databases:

1. Wallet Balance Lookup
2. Transaction History
3. Merchant Payment Reporting
4. Daily Transaction Volume
5. Ledger Reconciliation
6. Audit Log Search

---

## Observations

### Wallet Balance Lookup

PostgreSQL: Used the unique index created by the `wallet_number` constraint. No additional query-specific index was needed.

MySQL: Used the unique constraint index for the point lookup. No table scan was required.

SQL Server: Used a unique index seek on `wallet_number` with a clustered lookup for remaining columns.

Oracle: Used an index unique scan through the wallet-number constraint index.

---

### Transaction History

PostgreSQL: The query-specific `(wallet_id, created_at DESC)` index changed the plan from a sequential scan/hash join pattern to an index scan/nested loop pattern and reduced execution time from about 79 ms to about 3 ms.

MySQL: The same index produced a smaller gain because MySQL was already using existing foreign key indexes for the same access path.

SQL Server: The index changed access to `transactions` from a clustered index scan to an index seek and reduced estimated rows read from 100000 to about 10.

Oracle: The index changed the plan from full table scans/hash join to index range scan/nested loops and reduced plan cost from 264 to 37.

---

### Merchant Payment Reporting

PostgreSQL: The composite `(status, merchant_id)` index was not used because `status = 'SUCCESS'` matched most rows. The plan still improved through an aggregation strategy change from group aggregate to hash aggregate.

MySQL: The composite index changed the join order. MySQL scanned the smaller `merchants` table first and then used indexed lookups into `payments`.

SQL Server: The plan remained unchanged. SQL Server continued scanning `payments` because the status predicate was not selective enough.

Oracle: The plan remained unchanged. Oracle continued with full table scans and hash aggregation because most payment rows matched the filter.

---

### Daily Transaction Volume

PostgreSQL: The `created_at` index changed access from a sequential scan to a bitmap index scan and reduced execution time from about 18 ms to about 3 ms.

MySQL: The `created_at` index changed access from a table scan to an index range scan and reduced execution time from about 35 ms to about 12 ms.

SQL Server: The plan shape remained a clustered index scan with hash aggregation and sort. The new `created_at` index was not selected.

Oracle: The plan shape remained full table scan, hash group by, and sort. The timestamp predicate shape prevented simple index range access.

---

### Ledger Reconciliation

PostgreSQL: The `ledger_entries(transaction_id)` index changed the plan from hash join/hash aggregate to merge join/group aggregate and reduced execution time from about 146 ms to about 70 ms.

MySQL: MySQL already had an existing foreign-key index that the optimizer could use. The explicit index produced a modest improvement but did not fundamentally change the nested-loop plan.

SQL Server: The plan remained scan-and-sort with merge join and stream aggregate. The new ledger index was not selected.

Oracle: The plan remained full scans with hash join and hash group by. The ledger index was not selected because the join touched a large portion of the tables.

---

### Audit Log Search

PostgreSQL: The composite `(entity_name, action, created_at DESC)` index changed the plan from a sequential scan plus top-N sort to an ordered index scan.

MySQL: The index changed the plan from a table scan plus sort to a composite index lookup that returned the first 50 matching rows directly.

SQL Server: The index changed access from a clustered index scan plus sort to an index seek with clustered key lookups. Logical reads dropped from 1070 to 314.

Oracle: The index changed access from table access full plus sort order by stopkey to an index range scan. Plan cost dropped from 617 to 54.

---

## Conclusion

Different databases often solve the same query scenario using different execution strategies.

The plan change is the part worth reading first. Elapsed time helps, but it is hard to explain without the access path, join strategy, sort, and row estimates next to it.
