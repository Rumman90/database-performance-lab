# Experiment Flow

This is the loop used for each query scenario.

```mermaid
flowchart LR
    A["Start database containers"] --> B["Load schema"]
    B --> C["Seed sample fintech data"]
    C --> D["Run query before adding indexes"]
    D --> E["Capture baseline execution plan"]
    E --> F["Add query-specific index"]
    F --> G["Refresh database statistics"]
    G --> H["Run the same query again"]
    H --> I["Capture after-index execution plan"]
    I --> J["Compare access path, rows, joins, sort, and cost"]
    J --> K["Record results in experiment-results.md"]
```

The same loop is used for PostgreSQL, MySQL, SQL Server, and Oracle.
