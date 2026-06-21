ALTER SESSION SET CONTAINER = FREEPDB1;

INSERT INTO performance_lab.users (
    first_name, last_name, email, phone, status, created_at
)
SELECT
    'User' || LEVEL,
    'Test' || LEVEL,
    'user' || LEVEL || '@example.com',
    '+92300123' || LEVEL,
    CASE WHEN MOD(LEVEL, 10) = 0 THEN 'INACTIVE' ELSE 'ACTIVE' END,
    CURRENT_TIMESTAMP - NUMTODSINTERVAL(LEVEL, 'DAY')
FROM dual
CONNECT BY LEVEL <= 10000;

INSERT INTO performance_lab.wallets (
    user_id, wallet_number, currency, balance, status, created_at
)
SELECT
    id,
    'WALLET-' || id,
    'PKR',
    ROUND(DBMS_RANDOM.VALUE(0, 100000), 2),
    'ACTIVE',
    created_at
FROM performance_lab.users;

INSERT INTO performance_lab.merchants (
    merchant_code, merchant_name, category, status, created_at
)
SELECT
    'MERCH-' || LEVEL,
    'Merchant ' || LEVEL,
    CASE
        WHEN MOD(LEVEL, 4) = 0 THEN 'GROCERY'
        WHEN MOD(LEVEL, 4) = 1 THEN 'FUEL'
        WHEN MOD(LEVEL, 4) = 2 THEN 'ECOMMERCE'
        ELSE 'RESTAURANT'
    END,
    'ACTIVE',
    CURRENT_TIMESTAMP - NUMTODSINTERVAL(LEVEL, 'DAY')
FROM dual
CONNECT BY LEVEL <= 500;

INSERT INTO performance_lab.transactions (
    wallet_id, transaction_type, amount, currency, status, reference_number, created_at
)
SELECT
    TRUNC(DBMS_RANDOM.VALUE(1, 10001)),
    CASE
        WHEN MOD(LEVEL, 3) = 0 THEN 'DEBIT'
        WHEN MOD(LEVEL, 3) = 1 THEN 'CREDIT'
        ELSE 'TRANSFER'
    END,
    ROUND(DBMS_RANDOM.VALUE(0, 50000), 2),
    'PKR',
    CASE
        WHEN MOD(LEVEL, 20) = 0 THEN 'FAILED'
        WHEN MOD(LEVEL, 15) = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    'TXN-' || LEVEL,
    CURRENT_TIMESTAMP - NUMTODSINTERVAL(TRUNC(DBMS_RANDOM.VALUE(0, 365)), 'DAY')
FROM dual
CONNECT BY LEVEL <= 100000;

INSERT INTO performance_lab.ledger_entries (
    transaction_id, entry_type, amount, created_at
)
SELECT
    id,
    CASE
        WHEN transaction_type = 'DEBIT' THEN 'DEBIT'
        ELSE 'CREDIT'
    END,
    amount,
    created_at
FROM performance_lab.transactions;

INSERT INTO performance_lab.payments (
    wallet_id, merchant_id, amount, currency, status, reference_number, created_at
)
SELECT
    TRUNC(DBMS_RANDOM.VALUE(1, 10001)),
    TRUNC(DBMS_RANDOM.VALUE(1, 501)),
    ROUND(DBMS_RANDOM.VALUE(0, 25000), 2),
    'PKR',
    CASE
        WHEN MOD(LEVEL, 20) = 0 THEN 'FAILED'
        WHEN MOD(LEVEL, 15) = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    'PAY-' || LEVEL,
    CURRENT_TIMESTAMP - NUMTODSINTERVAL(TRUNC(DBMS_RANDOM.VALUE(0, 365)), 'DAY')
FROM dual
CONNECT BY LEVEL <= 50000;

INSERT INTO performance_lab.beneficiaries (
    wallet_id, beneficiary_name, account_number, bank_name, created_at
)
SELECT
    TRUNC(DBMS_RANDOM.VALUE(1, 10001)),
    'Beneficiary ' || LEVEL,
    'ACC-' || LEVEL,
    CASE
        WHEN MOD(LEVEL, 3) = 0 THEN 'HBL'
        WHEN MOD(LEVEL, 3) = 1 THEN 'UBL'
        ELSE 'Meezan Bank'
    END,
    CURRENT_TIMESTAMP - NUMTODSINTERVAL(TRUNC(DBMS_RANDOM.VALUE(0, 365)), 'DAY')
FROM dual
CONNECT BY LEVEL <= 20000;

INSERT INTO performance_lab.audit_logs (
    entity_name, entity_id, action, performed_by, created_at
)
SELECT
    CASE
        WHEN MOD(LEVEL, 4) = 0 THEN 'WALLET'
        WHEN MOD(LEVEL, 4) = 1 THEN 'PAYMENT'
        WHEN MOD(LEVEL, 4) = 2 THEN 'TRANSACTION'
        ELSE 'USER'
    END,
    TRUNC(DBMS_RANDOM.VALUE(1, 10001)),
    CASE
        WHEN MOD(LEVEL, 3) = 0 THEN 'CREATED'
        WHEN MOD(LEVEL, 3) = 1 THEN 'UPDATED'
        ELSE 'STATUS_CHANGED'
    END,
    'system',
    CURRENT_TIMESTAMP - NUMTODSINTERVAL(TRUNC(DBMS_RANDOM.VALUE(0, 365)), 'DAY')
FROM dual
CONNECT BY LEVEL <= 100000;

COMMIT;