# Innovation: Smart Automation (nightly alerts)

**Project:** MilkTrack, Dairy Milk Collection and Quality Monitoring System
**Student:** ISHIMWE Pitie | **ID:** 29767 | **Group:** B | **PDB:** `b_29767_pitie_milktrack_db`

## What it does
The database acts on its own. Every night at 23:00 an Oracle Scheduler job (`JOB_MILKTRACK_NIGHTLY_ALERTS`) runs the PL/SQL procedure `sp_generate_alerts`, which writes alerts into the `ALERTS` table for the centre manager:

| Alert type | Rule |
|---|---|
| `INACTIVE_FARMER` | Farmer with no delivery in the last 30 days |
| `LOW_QUALITY_CENTRE` | Centre with 5 or more low-grade tests in the last 30 days |
| `UNPAID_DELIVERY` | Accepted delivery with no payment after 7 days |

An open alert is never duplicated: the procedure skips a farmer, centre or delivery that already has an OPEN alert.

## Tool and version
Oracle Database 21c Enterprise Edition, `DBMS_SCHEDULER` (no extra software needed). Scripts are run in SQL*Plus.

## How to connect and run
Replace the placeholders with your own values.

```
sqlplus <admin_user>/<your_password>@//<host>:1521/<your_pdb_name>
@innovation/01_alerts_table.sql
@innovation/02_sp_generate_alerts.sql
@innovation/03_scheduler_job.sql
@innovation/04_innovation_security.sql
@innovation/05_demo_alerts.sql
```

`05_demo_alerts.sql` is the live demo: job schedule, run now, job history, open alerts by type and centre, latest alerts.

## Security
- Business rules stay in PL/SQL. The job only reads the business tables and writes to `ALERTS`; it never inserts or updates farmers, deliveries, quality tests or payments, so the Phase VI weekday/holiday triggers cannot be bypassed.
- Least privilege: only `role_milk_auditor` can read `ALERTS`, and nobody except the owner can change it. The clerk cannot read it, run `sp_generate_alerts` or create scheduler jobs (`ORA-01031`).
- A weekday INSERT by the clerk is still denied by the trigger and recorded as DENIED in `AUDIT_LOG` (see `04_innovation_security.sql`).
- The job runs a stored procedure (not dynamic SQL), so there is no injection surface. No passwords are stored in this repository.

## Results (from the live run)
- Job status: SUCCEEDED (manual run and scheduled run, see `screenshots/`).
- 50 INACTIVE_FARMER alerts, 10 for each of the 5 centres.

## Screenshots
See `innovation/screenshots/`: table created, procedure created, job and history, security checks, demo output. Each shows the PDB name and time.
