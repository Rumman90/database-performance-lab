# Fintech Schema Diagram

The lab uses this simplified wallet and payments schema.

```mermaid
erDiagram

    USERS ||--o{ WALLETS : owns
    WALLETS ||--o{ TRANSACTIONS : creates
    TRANSACTIONS ||--o{ LEDGER_ENTRIES : generates

    WALLETS ||--o{ PAYMENTS : makes
    MERCHANTS ||--o{ PAYMENTS : receives

    WALLETS ||--o{ BENEFICIARIES : has

    USERS {
        bigint id
        string first_name
        string last_name
        string email
        string phone
        string status
        datetime created_at
    }

    WALLETS {
        bigint id
        bigint user_id
        string wallet_number
        string currency
        decimal balance
        string status
        datetime created_at
    }

    TRANSACTIONS {
        bigint id
        bigint wallet_id
        string transaction_type
        decimal amount
        string currency
        string status
        string reference_number
        datetime created_at
    }

    LEDGER_ENTRIES {
        bigint id
        bigint transaction_id
        string entry_type
        decimal amount
        datetime created_at
    }

    PAYMENTS {
        bigint id
        bigint wallet_id
        bigint merchant_id
        decimal amount
        string currency
        string status
        string reference_number
        datetime created_at
    }

    MERCHANTS {
        bigint id
        string merchant_code
        string merchant_name
        string category
        string status
        datetime created_at
    }

    BENEFICIARIES {
        bigint id
        bigint wallet_id
        string beneficiary_name
        string account_number
        string bank_name
        datetime created_at
    }

    AUDIT_LOGS {
        bigint id
        string entity_name
        bigint entity_id
        string action
        string performed_by
        datetime created_at
    }
