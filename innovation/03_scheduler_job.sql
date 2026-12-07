-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 SERVEROUTPUT ON
COLUMN job_name FORMAT A22
COLUMN repeat_interval FORMAT A32
COLUMN status FORMAT A12
SHOW CON_NAME

BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_MILKTRACK_NIGHTLY_ALERTS',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'SP_GENERATE_ALERTS',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY;BYHOUR=23;BYMINUTE=0;BYSECOND=0',
    enabled         => TRUE,
    comments        => 'MilkTrack: nightly alerts (inactive farmers, low quality, unpaid)');
END;
/

-- Run it once now so we can see it work
EXEC DBMS_SCHEDULER.RUN_JOB('JOB_MILKTRACK_NIGHTLY_ALERTS', use_current_session => FALSE);
EXEC DBMS_SESSION.SLEEP(3)

SELECT job_name, enabled, repeat_interval, run_count, TO_CHAR(next_run_date,'YYYY-MM-DD HH24:MI') AS next_run
FROM user_scheduler_jobs;

SELECT job_name, status, TO_CHAR(log_date,'YYYY-MM-DD HH24:MI:SS') AS log_date
FROM user_scheduler_job_run_details
ORDER BY log_date DESC FETCH FIRST 3 ROWS ONLY;

SELECT alert_id, alert_type, farmer_id, centre_id, SUBSTR(message,1,60) AS message, status
FROM alerts
ORDER BY alert_id FETCH FIRST 10 ROWS ONLY;

SELECT SYSDATE FROM dual;