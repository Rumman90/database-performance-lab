INSERT INTO users (first_name, last_name, email, phone, status, created_at)
SELECT
    'User' || gs,
    'Test' || gs,
    'user' || gs || '@example.com',
    '+92300123' || gs,
    CASE WHEN gs % 10 = 0 THEN 'INACTIVE' ELSE 'ACTIVE' END,
    NOW() - (gs || ' days')::interval
FROM generate_series(1, 10000) gs;

INSERT INTO wallets (user_id, wallet_number, currency, balance, status, created_at)
SELECT
    id,
    'WALLET-' || id,
    'PKR',
    ROUND((random() * 100000)::numeric, 2),
    'ACTIVE',
    created_at
FROM users;

INSERT INTO merchants (merchant_code, merchant_name, category, status, created_at)
SELECT
    'MERCH-' || gs,
    'Merchant ' || gs,
    CASE 
        WHEN gs % 4 = 0 THEN 'GROCERY'
        WHEN gs % 4 = 1 THEN 'FUEL'
        WHEN gs % 4 = 2 THEN 'ECOMMERCE'
        ELSE 'RESTAURANT'
    END,
    'ACTIVE',
    NOW() - (gs || ' days')::interval
FROM generate_series(1, 500) gs;

INSERT INTO transactions (
    wallet_id,
    transaction_type,
    amount,
    currency,
    status,
    reference_number,
    created_at
)
SELECT
    ((random() * 9999)::int + 1),
    CASE 
        WHEN gs % 3 = 0 THEN 'DEBIT'
        WHEN gs % 3 = 1 THEN 'CREDIT'
        ELSE 'TRANSFER'
    END,
    ROUND((random() * 50000)::numeric, 2),
    'PKR',
    CASE 
        WHEN gs % 20 = 0 THEN 'FAILED'
        WHEN gs % 15 = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    'TXN-' || gs,
    NOW() - ((random() * 365)::int || ' days')::interval
FROM generate_series(1, 100000) gs;

INSERT INTO ledger_entries (
    transaction_id,
    entry_type,
    amount,
    created_at
)
SELECT
    id,
    CASE 
        WHEN transaction_type = 'DEBIT' THEN 'DEBIT'
        ELSE 'CREDIT'
    END,
    amount,
    created_at
FROM transactions;

INSERT INTO payments (
    wallet_id,
    merchant_id,
    amount,
    currency,
    status,
    reference_number,
    created_at
)
SELECT
    ((random() * 9999)::int + 1),
    ((random() * 499)::int + 1),
    ROUND((random() * 25000)::numeric, 2),
    'PKR',
    CASE 
        WHEN gs % 20 = 0 THEN 'FAILED'
        WHEN gs % 15 = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    'PAY-' || gs,
    NOW() - ((random() * 365)::int || ' days')::interval
FROM generate_series(1, 50000) gs;

INSERT INTO beneficiaries (
    wallet_id,
    beneficiary_name,
    account_number,
    bank_name,
    created_at
)
SELECT
    ((random() * 9999)::int + 1),
    'Beneficiary ' || gs,
    'ACC-' || gs,
    CASE 
        WHEN gs % 3 = 0 THEN 'HBL'
        WHEN gs % 3 = 1 THEN 'UBL'
        ELSE 'Meezan Bank'
    END,
    NOW() - ((random() * 365)::int || ' days')::interval
FROM generate_series(1, 20000) gs;

INSERT INTO audit_logs (
    entity_name,
    entity_id,
    action,
    performed_by,
    created_at
)
SELECT
    CASE 
        WHEN gs % 4 = 0 THEN 'WALLET'
        WHEN gs % 4 = 1 THEN 'PAYMENT'
        WHEN gs % 4 = 2 THEN 'TRANSACTION'
        ELSE 'USER'
    END,
    ((random() * 10000)::int + 1),
    CASE 
        WHEN gs % 3 = 0 THEN 'CREATED'
        WHEN gs % 3 = 1 THEN 'UPDATED'
        ELSE 'STATUS_CHANGED'
    END,
    'system',
    NOW() - ((random() * 365)::int || ' days')::interval
FROM generate_series(1, 100000) gs;