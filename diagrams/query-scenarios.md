# Query Scenarios

Each query below maps to the main tables it touches and the index pattern tested for it.

```mermaid
flowchart TB
    W1["Wallet Balance Lookup"] --> T1["wallets"]
    T1 --> I1["UNIQUE(wallet_number)"]

    W2["User Transaction History"] --> T2["users"]
    W2 --> T3["wallets"]
    W2 --> T4["transactions"]
    T4 --> I2["transactions(wallet_id, created_at DESC)"]

    W3["Merchant Payment Reporting"] --> T5["payments"]
    W3 --> T6["merchants"]
    T5 --> I3["payments(status, merchant_id)"]

    W4["Daily Transaction Volume"] --> T7["transactions"]
    T7 --> I4["transactions(created_at)"]

    W5["Ledger Reconciliation"] --> T8["transactions"]
    W5 --> T9["ledger_entries"]
    T9 --> I5["ledger_entries(transaction_id)"]

    W6["Audit Log Search"] --> T10["audit_logs"]
    T10 --> I6["audit_logs(entity_name, action, created_at DESC)"]
```

The index names shown here are the exact index patterns used in the before-and-after tests.
