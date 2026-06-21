-- =====================================================
-- Oracle Performance Queries
-- Schema: performance_lab
-- Purpose: Common fintech query scenarios
-- =====================================================

ALTER SESSION SET CURRENT_SCHEMA = performance_lab;

-- 1. Wallet Balance Lookup
EXPLAIN PLAN FOR
SELECT
    id,
    wallet_number,
    balance,
    currency,
    status
FROM wallets
WHERE wallet_number = 'WALLET-1000';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


-- 2. User Transaction History
EXPLAIN PLAN FOR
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
FETCH FIRST 20 ROWS ONLY;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


-- 3. Merchant Payment Report
EXPLAIN PLAN FOR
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
FETCH FIRST 10 ROWS ONLY;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


-- 4. Daily Transaction Volume
EXPLAIN PLAN FOR
SELECT
    TRUNC(created_at) AS transaction_date,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM transactions
WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '30' DAY
GROUP BY TRUNC(created_at)
ORDER BY transaction_date DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


-- 5. Ledger Reconciliation
EXPLAIN PLAN FOR
SELECT
    t.id,
    t.reference_number,
    t.amount,
    SUM(le.amount) AS ledger_amount
FROM transactions t
JOIN ledger_entries le ON le.transaction_id = t.id
WHERE t.status = 'SUCCESS'
GROUP BY t.id, t.reference_number, t.amount
HAVING t.amount <> SUM(le.amount);

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


-- 6. Audit Log Search
EXPLAIN PLAN FOR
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
FETCH FIRST 50 ROWS ONLY;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
