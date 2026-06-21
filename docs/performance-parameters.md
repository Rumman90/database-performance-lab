# Performance Parameters

These are the knobs that usually matter when query plans are not the whole story.

This lab does not tune these settings. They are listed here because they often explain why the same query behaves differently on another machine or under a different load.

---

# PostgreSQL

## Memory

| Parameter            | Purpose                                      |
| -------------------- | -------------------------------------------- |
| shared_buffers       | Database buffer cache                        |
| work_mem             | Memory for sorting and hashing               |
| maintenance_work_mem | Memory for VACUUM and maintenance operations |
| effective_cache_size | Estimated operating system cache             |

## Connections

| Parameter       | Purpose                        |
| --------------- | ------------------------------ |
| max_connections | Maximum concurrent connections |

## Checkpoints

| Parameter          | Purpose                      |
| ------------------ | ---------------------------- |
| checkpoint_timeout | Checkpoint interval          |
| max_wal_size       | WAL growth before checkpoint |

## Statistics

| Parameter                 | Purpose                      |
| ------------------------- | ---------------------------- |
| default_statistics_target | Statistics collection detail |

---

# MySQL

## Memory

| Parameter               | Purpose           |
| ----------------------- | ----------------- |
| innodb_buffer_pool_size | Main InnoDB cache |
| innodb_log_buffer_size  | Redo log buffer   |
| sort_buffer_size        | Sort operations   |
| join_buffer_size        | Join operations   |

## Connections

| Parameter       | Purpose                        |
| --------------- | ------------------------------ |
| max_connections | Maximum concurrent connections |

## Logging

| Parameter            | Purpose            |
| -------------------- | ------------------ |
| innodb_log_file_size | Redo log size      |
| slow_query_log       | Slow query logging |

## Statistics

| Parameter               | Purpose                         |
| ----------------------- | ------------------------------- |
| innodb_stats_persistent | Persistent optimizer statistics |

---

# SQL Server

## Memory

| Parameter         | Purpose              |
| ----------------- | -------------------- |
| max server memory | Maximum memory usage |
| min server memory | Minimum memory usage |

## Parallelism

| Parameter                          | Purpose                  |
| ---------------------------------- | ------------------------ |
| max degree of parallelism (MAXDOP) | Parallel query execution |
| cost threshold for parallelism     | Parallelism trigger      |

## Statistics

| Parameter              | Purpose                       |
| ---------------------- | ----------------------------- |
| AUTO_CREATE_STATISTICS | Automatic statistics creation |
| AUTO_UPDATE_STATISTICS | Automatic statistics updates  |

## Query Store

| Feature     | Purpose                   |
| ----------- | ------------------------- |
| Query Store | Query performance history |

---

# Oracle

## Memory

| Parameter            | Purpose                   |
| -------------------- | ------------------------- |
| SGA_TARGET           | Shared memory allocation  |
| PGA_AGGREGATE_TARGET | Process memory allocation |

## Connections

| Parameter | Purpose           |
| --------- | ----------------- |
| PROCESSES | Maximum processes |
| SESSIONS  | Maximum sessions  |

## Optimizer

| Parameter                  | Purpose             |
| -------------------------- | ------------------- |
| OPTIMIZER_MODE             | Optimizer strategy  |
| OPTIMIZER_DYNAMIC_SAMPLING | Statistics sampling |

## Statistics

| Feature    | Purpose                       |
| ---------- | ----------------------------- |
| DBMS_STATS | Statistics collection package |

---

# Common Areas To Check

Across the four engines, these areas are worth checking before blaming the query text alone:

* Memory configuration
* Connection management
* Statistics quality
* Index design
* Query execution plans
* Checkpoint and logging behavior
* Parallel execution settings

---

# Notes

Parameter values depend on:

* Hardware resources
* Available memory
* Data volume
* Query patterns
* Concurrent workload
* Database version

There is no fixed value that works everywhere. The right setting depends on the workload, hardware, and concurrency level.
