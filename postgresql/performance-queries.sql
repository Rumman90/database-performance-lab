-- =====================================================
-- PostgreSQL Performance Queries
-- Database: performance_lab
-- Purpose: Common fintech query scenarios
-- =====================================================


-- 1. Wallet balance lookup
EXPLAIN ANALYZE
SELECT
    w.id,
    w.wallet_number,
    w.balance,
    w.currency,
    w.status
FROM wallets w
WHERE w.wallet_number = 'WALLET-1000';


-- 2. User transaction history
EXPLAIN ANALYZE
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


-- 3. Merchant payment report
EXPLAIN ANALYZE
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


-- 4. Daily transaction volume
EXPLAIN ANALYZE
SELECT
    DATE(t.created_at) AS transaction_date,
    COUNT(*) AS total_transactions,
    SUM(t.amount) AS total_amount
FROM transactions t
WHERE t.created_at >= NOW() - INTERVAL '30 days'
GROUP BY DATE(t.created_at)
ORDER BY transaction_date DESC;


-- 5. Ledger reconciliation
EXPLAIN ANALYZE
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


-- 6. Audit log search
EXPLAIN ANALYZE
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
