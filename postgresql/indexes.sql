-- =====================================================
-- PostgreSQL Indexes
-- Database: performance_lab
-- Indexes tested by the query scenarios
-- =====================================================


-- 1. Wallet balance lookup
-- Note: wallet_number already has a UNIQUE constraint, so PostgreSQL already created an index.
-- This index is not needed:
-- CREATE INDEX idx_wallets_wallet_number ON wallets (wallet_number);


-- User lookup by email
-- Note: email already has UNIQUE constraint, so PostgreSQL already created an index.
-- This index is not needed:
-- CREATE INDEX idx_users_email ON users (email);


-- 2. Transaction history by wallet and created_at
CREATE INDEX idx_transactions_wallet_created_at
ON transactions (wallet_id, created_at DESC);


-- 3. Merchant payment report
CREATE INDEX idx_payments_status_merchant
ON payments (status, merchant_id);


-- 4. Daily transaction volume
CREATE INDEX idx_transactions_created_at
ON transactions (created_at);


-- 5. Ledger reconciliation
CREATE INDEX idx_ledger_entries_transaction_id
ON ledger_entries (transaction_id);


-- 6. Audit log search
CREATE INDEX idx_audit_logs_entity_action_created_at
ON audit_logs (entity_name, action, created_at DESC);
