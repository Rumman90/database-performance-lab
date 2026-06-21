# Experiment Design

The lab uses one shared schema, one sample data shape, and a fixed set of query scenarios across all four engines.

Each query is run before and after adding the index that should help that query. Sometimes the index is used. Sometimes it is ignored. Both outcomes tell you something about the optimizer.

## Dataset

The seed scripts generate sample fintech data with similar row counts in each database.

| Table          | Approximate Rows |
| -------------- | ---------------- |
| users          | 10,000           |
| wallets        | 10,000           |
| merchants      | 500              |
| transactions   | 100,000          |
| ledger_entries | 100,000          |
| payments       | 50,000           |
| beneficiaries  | 20,000           |
| audit_logs     | 100,000          |

The data model is deliberately small:

* Each user has one wallet.
* Transactions are distributed across wallets and the previous 365 days.
* Ledger entries are generated from transactions.
* Payments are distributed across wallets, merchants, and the previous 365 days.
* Audit logs are distributed across entity names, actions, and the previous 365 days.

The random values are not identical across engines, so exact timings should not be compared as if this were a controlled benchmark.

## Query Scenarios

| Query Scenario | Purpose | Main Index Pattern |
| -------- | ------- | ------------------ |
| Wallet Balance Lookup | Point lookup by wallet number | Unique constraint on `wallet_number` |
| User Transaction History | Latest transactions for a user wallet | `(wallet_id, created_at DESC)` |
| Merchant Payment Reporting | Aggregate successful payments by merchant | `(status, merchant_id)` |
| Daily Transaction Volume | Date-range filtering and daily aggregation | `(created_at)` |
| Ledger Reconciliation | Join transactions to ledger entries | `(transaction_id)` on `ledger_entries` |
| Audit Log Search | Filter audit logs and return latest events | `(entity_name, action, created_at DESC)` |

## Experiment Sequence

Each query scenario uses the same basic process:

1. Start from the baseline schema and seed data.
2. Run the query before adding query-specific indexes.
3. Capture execution time, plan cost, access method, join strategy, sort behavior, and rows processed.
4. Add the relevant index.
5. Update or gather optimizer statistics.
6. Run the same query again.
7. Record the before and after behavior in `docs/experiment-results.md`.
8. Summarize the cross-engine behavior in `docs/engine-comparison.md`.

## Resetting The Lab

Docker volumes keep the initialized databases around. Use a clean reset when schema, seed data, or index state needs to be recreated.

```bash
docker compose down -v
docker compose up -d
```

## Statistics Commands

PostgreSQL:

```sql
ANALYZE;
```

MySQL:

```sql
ANALYZE TABLE table_name;
```

SQL Server:

```sql
UPDATE STATISTICS table_name;
```

Oracle:

```sql
BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS('PERFORMANCE_LAB');
END;
/
```

## Results Format

Each query scenario section in `docs/experiment-results.md` records:

* Query pattern
* Index added
* Before-index plan highlights
* After-index plan highlights
* Result table
* Cross-database summary
* Query lesson
