# Contributing

If you add something here, make it easy for another engineer to rerun.

This project is built around repeatable database experiments. A good contribution should include enough detail for another engineer to rerun it and see roughly the same plan shape.

## Running The Lab

Start the database containers:

```bash
docker compose up -d
```

Reset the lab when schema, seed data, or index state needs to be recreated:

```bash
docker compose down -v
docker compose up -d
```

Docker volumes preserve database state. A restart does not reload schema and seed scripts.

## Contribution Areas

Good contribution areas:

* New query scenarios
* Improved seed data distribution
* Additional execution plan observations
* Database-specific tuning notes
* Documentation improvements
* Diagram improvements
* Fixes for setup or compatibility issues

## Adding A Query Scenario

When adding a query scenario:

1. Add the query to each database folder where applicable.
2. Keep the query logically equivalent across engines.
3. Add the query scenario to `docs/experiment-design.md`.
4. Add or update the relevant index script.
5. Capture before-index and after-index plans.
6. Record results in `docs/experiment-results.md`.
7. Summarize cross-engine behavior in `docs/engine-comparison.md`.

## Recording Results

Results should include:

* Query pattern
* Index added
* Before-index plan highlights
* After-index plan highlights
* Execution time or plan cost
* Rows scanned or estimated rows
* Access method
* Join strategy, if applicable
* Sort or aggregation behavior
* Practical observation

Record execution plans as text. They are easier to review, search, and compare later.

## Claims And Interpretation

Avoid broad claims like:

```text
Database X is faster than Database Y.
```

Write the claim around the query that was tested:

```text
For this query scenario and dataset, PostgreSQL changed from a sequential scan to an index scan after the composite index was added.
```

This project compares plan choices and indexing effects. It does not rank database engines.

## Documentation Style

Keep documentation:

* Concise
* Technical
* Evidence-based
* Consistent with the existing file names and structure
