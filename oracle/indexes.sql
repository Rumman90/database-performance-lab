ALTER SESSION SET CURRENT_SCHEMA = performance_lab;

-- wallet_number and email already have UNIQUE constraints.
-- Oracle creates supporting indexes for those constraints.

-- 2. Transaction history by wallet and created_at
CREATE INDEX idx_transactions_wallet_created_at
ON transactions(wallet_id, created_at DESC);

-- 3. Merchant payment report
CREATE INDEX idx_payments_status_merchant
ON payments(status, merchant_id);

-- 4. Daily transaction volume
CREATE INDEX idx_transactions_created_at
ON transactions(created_at);

-- 5. Ledger reconciliation
CREATE INDEX idx_ledger_entries_transaction_id
ON ledger_entries(transaction_id);

-- 6. Audit log search
CREATE INDEX idx_audit_logs_entity_action_created_at
ON audit_logs(entity_name, action, created_at DESC);

BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS('PERFORMANCE_LAB');
END;
/
