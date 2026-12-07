-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 SERVEROUTPUT ON
COLUMN message FORMAT A70
COLUMN job_name FORMAT A32
COLUMN status FORMAT A10
SHOW CON_NAME

PROMPT === 1. The scheduled job and when it runs next ===
SELECT job_name, enabled, run_count, TO_CHAR(next_run_date,'YYYY-MM-DD HH24:MI') AS next_run
FROM user_scheduler_jobs;

PROMPT === 2. Run the job now (same as the 23:00 run) ===
EXEC DBMS_SCHEDULER.RUN_JOB('JOB_MILKTRACK_NIGHTLY_ALERTS', use_current_session => FALSE)
EXEC DBMS_SESSION.SLEEP(3)

PROMPT === 3. Job history ===
SELECT job_name, status, TO_CHAR(log_date,'YYYY-MM-DD HH24:MI:SS') AS log_date
FROM user_scheduler_job_run_details ORDER BY log_date DESC FETCH FIRST 3 ROWS ONLY;

PROMPT === 4. What the manager sees: open alerts by type and centre ===
SELECT a.alert_type, c.centre_name, COUNT(*) AS open_alerts
FROM alerts a LEFT JOIN collection_centres c ON c.centre_id = a.centre_id
WHERE a.status = 'OPEN'
GROUP BY a.alert_type, c.centre_name ORDER BY open_alerts DESC FETCH FIRST 10 ROWS ONLY;

PROMPT === 5. Latest alerts ===
SELECT alert_id, alert_type, message FROM alerts ORDER BY alert_id DESC FETCH FIRST 5 ROWS ONLY;
SELECT SYSDATE FROM dual;