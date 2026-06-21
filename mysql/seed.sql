SET @i = 0;

INSERT INTO users (first_name, last_name, email, phone, status, created_at)
SELECT
    CONCAT('User', n),
    CONCAT('Test', n),
    CONCAT('user', n, '@example.com'),
    CONCAT('+92300123', n),
    CASE WHEN n % 10 = 0 THEN 'INACTIVE' ELSE 'ACTIVE' END,
    DATE_SUB(NOW(), INTERVAL n DAY)
FROM (
    SELECT @i := @i + 1 AS n
    FROM information_schema.columns a
    CROSS JOIN information_schema.columns b
    LIMIT 10000
) numbers;


INSERT INTO wallets (user_id, wallet_number, currency, balance, status, created_at)
SELECT
    id,
    CONCAT('WALLET-', id),
    'PKR',
    ROUND(RAND() * 100000, 2),
    'ACTIVE',
    created_at
FROM users;


SET @i = 0;

INSERT INTO merchants (merchant_code, merchant_name, category, status, created_at)
SELECT
    CONCAT('MERCH-', n),
    CONCAT('Merchant ', n),
    CASE
        WHEN n % 4 = 0 THEN 'GROCERY'
        WHEN n % 4 = 1 THEN 'FUEL'
        WHEN n % 4 = 2 THEN 'ECOMMERCE'
        ELSE 'RESTAURANT'
    END,
    'ACTIVE',
    DATE_SUB(NOW(), INTERVAL n DAY)
FROM (
    SELECT @i := @i + 1 AS n
    FROM information_schema.columns
    LIMIT 500
) numbers;


SET @i = 0;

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
    FLOOR(1 + RAND() * 10000),
    CASE
        WHEN n % 3 = 0 THEN 'DEBIT'
        WHEN n % 3 = 1 THEN 'CREDIT'
        ELSE 'TRANSFER'
    END,
    ROUND(RAND() * 50000, 2),
    'PKR',
    CASE
        WHEN n % 20 = 0 THEN 'FAILED'
        WHEN n % 15 = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    CONCAT('TXN-', n),
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 365) DAY)
FROM (
    SELECT @i := @i + 1 AS n
    FROM information_schema.columns a
    CROSS JOIN information_schema.columns b
    LIMIT 100000
) numbers;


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


SET @i = 0;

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
    FLOOR(1 + RAND() * 10000),
    FLOOR(1 + RAND() * 500),
    ROUND(RAND() * 25000, 2),
    'PKR',
    CASE
        WHEN n % 20 = 0 THEN 'FAILED'
        WHEN n % 15 = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    CONCAT('PAY-', n),
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 365) DAY)
FROM (
    SELECT @i := @i + 1 AS n
    FROM information_schema.columns a
    CROSS JOIN information_schema.columns b
    LIMIT 50000
) numbers;


SET @i = 0;

INSERT INTO beneficiaries (
    wallet_id,
    beneficiary_name,
    account_number,
    bank_name,
    created_at
)
SELECT
    FLOOR(1 + RAND() * 10000),
    CONCAT('Beneficiary ', n),
    CONCAT('ACC-', n),
    CASE
        WHEN n % 3 = 0 THEN 'HBL'
        WHEN n % 3 = 1 THEN 'UBL'
        ELSE 'Meezan Bank'
    END,
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 365) DAY)
FROM (
    SELECT @i := @i + 1 AS n
    FROM information_schema.columns a
    CROSS JOIN information_schema.columns b
    LIMIT 20000
) numbers;


SET @i = 0;

INSERT INTO audit_logs (
    entity_name,
    entity_id,
    action,
    performed_by,
    created_at
)
SELECT
    CASE
        WHEN n % 4 = 0 THEN 'WALLET'
        WHEN n % 4 = 1 THEN 'PAYMENT'
        WHEN n % 4 = 2 THEN 'TRANSACTION'
        ELSE 'USER'
    END,
    FLOOR(1 + RAND() * 10000),
    CASE
        WHEN n % 3 = 0 THEN 'CREATED'
        WHEN n % 3 = 1 THEN 'UPDATED'
        ELSE 'STATUS_CHANGED'
    END,
    'system',
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 365) DAY)
FROM (
    SELECT @i := @i + 1 AS n
    FROM information_schema.columns a
    CROSS JOIN information_schema.columns b
    LIMIT 100000
) numbers;