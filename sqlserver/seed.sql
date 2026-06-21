USE performance_lab;
GO

;WITH Numbers AS
(
    SELECT TOP (10000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO users
(
    first_name,
    last_name,
    email,
    phone,
    status,
    created_at
)
SELECT
    CONCAT('User', n),
    CONCAT('Test', n),
    CONCAT('user', n, '@example.com'),
    CONCAT('+92300123', n),
    CASE WHEN n % 10 = 0 THEN 'INACTIVE' ELSE 'ACTIVE' END,
    DATEADD(DAY, -n, SYSDATETIME())
FROM Numbers;
GO

INSERT INTO wallets
(
    user_id,
    wallet_number,
    currency,
    balance,
    status,
    created_at
)
SELECT
    id,
    CONCAT('WALLET-', id),
    'PKR',
    CAST(RAND(CHECKSUM(NEWID())) * 100000 AS DECIMAL(18,2)),
    'ACTIVE',
    created_at
FROM users;
GO

;WITH Numbers AS
(
    SELECT TOP (500)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO merchants
(
    merchant_code,
    merchant_name,
    category,
    status,
    created_at
)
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
    DATEADD(DAY, -n, SYSDATETIME())
FROM Numbers;
GO

;WITH Numbers AS
(
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
    CROSS JOIN sys.objects c
)
INSERT INTO transactions
(
    wallet_id,
    transaction_type,
    amount,
    currency,
    status,
    reference_number,
    created_at
)
SELECT
    ABS(CHECKSUM(NEWID())) % 10000 + 1,
    CASE
        WHEN n % 3 = 0 THEN 'DEBIT'
        WHEN n % 3 = 1 THEN 'CREDIT'
        ELSE 'TRANSFER'
    END,
    CAST(RAND(CHECKSUM(NEWID())) * 50000 AS DECIMAL(18,2)),
    'PKR',
    CASE
        WHEN n % 20 = 0 THEN 'FAILED'
        WHEN n % 15 = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    CONCAT('TXN-', n),
    DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 365), SYSDATETIME())
FROM Numbers;
GO

INSERT INTO ledger_entries
(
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
GO

;WITH Numbers AS
(
    SELECT TOP (50000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
    CROSS JOIN sys.objects c
)
INSERT INTO payments
(
    wallet_id,
    merchant_id,
    amount,
    currency,
    status,
    reference_number,
    created_at
)
SELECT
    ABS(CHECKSUM(NEWID())) % 10000 + 1,
    ABS(CHECKSUM(NEWID())) % 500 + 1,
    CAST(RAND(CHECKSUM(NEWID())) * 25000 AS DECIMAL(18,2)),
    'PKR',
    CASE
        WHEN n % 20 = 0 THEN 'FAILED'
        WHEN n % 15 = 0 THEN 'PENDING'
        ELSE 'SUCCESS'
    END,
    CONCAT('PAY-', n),
    DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 365), SYSDATETIME())
FROM Numbers;
GO

;WITH Numbers AS
(
    SELECT TOP (20000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
    CROSS JOIN sys.objects c
)
INSERT INTO beneficiaries
(
    wallet_id,
    beneficiary_name,
    account_number,
    bank_name,
    created_at
)
SELECT
    ABS(CHECKSUM(NEWID())) % 10000 + 1,
    CONCAT('Beneficiary ', n),
    CONCAT('ACC-', n),
    CASE
        WHEN n % 3 = 0 THEN 'HBL'
        WHEN n % 3 = 1 THEN 'UBL'
        ELSE 'Meezan Bank'
    END,
    DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 365), SYSDATETIME())
FROM Numbers;
GO

;WITH Numbers AS
(
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
    CROSS JOIN sys.objects c
)
INSERT INTO audit_logs
(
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
    ABS(CHECKSUM(NEWID())) % 10000 + 1,
    CASE
        WHEN n % 3 = 0 THEN 'CREATED'
        WHEN n % 3 = 1 THEN 'UPDATED'
        ELSE 'STATUS_CHANGED'
    END,
    'system',
    DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 365), SYSDATETIME())
FROM Numbers;
GO