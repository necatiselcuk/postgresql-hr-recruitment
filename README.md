# PostgreSQL Recruitment and HR Management

A PostgreSQL database for managing recruitment and HR records. It tracks job postings, applications, interviews, offers, employee records, and employment contracts.

## What it covers

- A normalized schema with 13 tables and 16 foreign keys for companies, candidates, applications, interviews, offers, and employment records.
- SQL reporting with joins, aggregation, and common table expressions. For example, one query finds postings with above-average application counts.
- Five views and five reusable functions for tasks such as listing open postings and counting applications per posting.
- Five stored procedures for the hiring workflow and five triggers that enforce rules such as keeping application dates within the posting period.
- Role-based access for HR administrators, recruiters, and report readers, plus transaction, indexing, and backup and restore exercises.

## Set up a local database

The commands below assume PostgreSQL is running locally and `psql` is available on your PATH. Run them from the repository root against a fresh project database. If you use an administrative user other than `postgres`, replace that username in the commands.

```sh
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f 01_database_creation.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 02_table_creation.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 03_constraints.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 04_sample_data.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 09_views.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 10_functions.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 11_stored_procedures.sql
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f 12_triggers.sql
```

## Run the demo

```sh
psql -U postgres -d group13_hr -v ON_ERROR_STOP=1 -f Demo.sql
```

The demo lists open postings, submits an application, schedules an interview, creates and accepts an offer, and creates an employee record and contract. It rolls back the demo changes and checks that `remaining_demo_employees` is `0`. The demo uses an open Production Supervisor posting from the sample data.

## Explore the SQL

| Files | Examples |
| --- | --- |
| [05_basic_queries.sql](05_basic_queries.sql), [06_advanced_queries.sql](06_advanced_queries.sql), [07_aggregation_cte.sql](07_aggregation_cte.sql) | Basic queries, joins, set operations, aggregation, and CTEs |
| [08_normalization.sql](08_normalization.sql) | Normalization examples |
| [13_indexes_optimization.sql](13_indexes_optimization.sql) | Before-and-after query plans with `EXPLAIN ANALYZE` |
| [14_transactions.sql](14_transactions.sql) | Commit, rollback, savepoints, repeatable read, and deadlock scenarios |
| [15_backup_recovery.txt](15_backup_recovery.txt) | Backup, restore, and verification walkthrough |
| [16_security.sql](16_security.sql) | Role setup and a test of what a report reader can access |

## ER diagram

[View the ER diagram](ER_Diagram.png)

## Team

Developed by Necati Selçuk and Mirac Alademiroğlu.
