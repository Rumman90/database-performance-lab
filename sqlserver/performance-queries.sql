USE performance_lab;
GO

-- 1. Wallet Balance Lookup

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    id,
    wallet_number,
    balance,
    currency,
    status
FROM wallets
WHERE wallet_number = 'WALLET-1000';
GO


-- 2. User Transaction History

SELECT TOP 20
    t.id,
    t.transaction_type,
    t.amount,
    t.currency,
    t.status,
    t.reference_number,
    t.created_at
FROM transactions t
JOIN wallets w
    ON w.id = t.wallet_id
JOIN users u
    ON u.id = w.user_id
WHERE u.email = 'user1000@example.com'
ORDER BY t.created_at DESC;
GO


-- 3. Merchant Payment Report

SELECT TOP 10
    m.merchant_name,
    m.category,
    COUNT(p.id) AS total_payments,
    SUM(p.amount) AS total_amount
FROM payments p
JOIN merchants m
    ON m.id = p.merchant_id
WHERE p.status = 'SUCCESS'
GROUP BY
    m.merchant_name,
    m.category
ORDER BY total_amount DESC;
GO


-- 4. Daily Transaction Volume

SELECT
    CAST(created_at AS DATE) AS transaction_date,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM transactions
WHERE created_at >= DATEADD(DAY, -30, GETDATE())
GROUP BY CAST(created_at AS DATE)
ORDER BY transaction_date DESC;
GO


-- 5. Ledger Reconciliation

SELECT
    t.id,
    t.reference_number,
    t.amount,
    SUM(le.amount) AS ledger_amount
FROM transactions t
JOIN ledger_entries le
    ON le.transaction_id = t.id
WHERE t.status = 'SUCCESS'
GROUP BY
    t.id,
    t.reference_number,
    t.amount
HAVING t.amount <> SUM(le.amount);
GO


-- 6. Audit Log Search

SELECT TOP 50
    id,
    entity_name,
    entity_id,
    action,
    performed_by,
    created_at
FROM audit_logs
WHERE entity_name = 'TRANSACTION'
AND action = 'STATUS_CHANGED'
ORDER BY created_at DESC;
GO