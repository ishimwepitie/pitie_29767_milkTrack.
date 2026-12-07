-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 SERVEROUTPUT ON
COLUMN action_time FORMAT A20
COLUMN operation FORMAT A10
COLUMN result FORMAT A10
COLUMN reason FORMAT A60
SHOW CON_NAME

PROMPT === A. Only the auditor may read ALERTS (least privilege) ===
GRANT SELECT ON alerts TO role_milk_auditor;
SELECT grantee, table_name, privilege FROM dba_tab_privs
WHERE table_name = 'ALERTS' AND owner = 'PITIE_ADMIN';

PROMPT === B. Clerk is blocked: cannot read alerts, run the job procedure or create jobs ===
CONNECT clerk1/ClerkPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW CON_NAME
SELECT COUNT(*) FROM pitie_admin.alerts;
EXEC pitie_admin.sp_generate_alerts
EXEC DBMS_SCHEDULER.CREATE_JOB(job_name=>'HACK_JOB', job_type=>'PLSQL_BLOCK', job_action=>'NULL;', enabled=>FALSE)

PROMPT === C. Auditor can read alerts but cannot change them ===
CONNECT auditor1/AuditorPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW CON_NAME
SELECT COUNT(*) AS alerts_visible FROM pitie_admin.alerts;
UPDATE pitie_admin.alerts SET status = 'CLOSED';
DELETE FROM pitie_admin.alerts;

PROMPT === D. Rules stay in PL/SQL: a weekday insert is still denied and audited ===
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW CON_NAME
UPDATE sys_config SET config_value = '2026-12-14' WHERE config_key = 'TEST_DATE';
COMMIT;
CONNECT clerk1/ClerkPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
INSERT INTO pitie_admin.farmers (full_name, phone, centre_id) VALUES ('Innov Test', '0788999002', 1);
ROLLBACK;
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
UPDATE sys_config SET config_value = NULL WHERE config_key = 'TEST_DATE';
COMMIT;
SELECT TO_CHAR(action_time,'YYYY-MM-DD HH24:MI') action_time, db_user, table_name, operation, result, SUBSTR(reason,1,60) reason
FROM audit_log ORDER BY audit_id DESC FETCH FIRST 3 ROWS ONLY;

PROMPT === E. The job runs only the stored procedure, as the owner ===
SELECT job_name, job_type, job_action, owner FROM user_scheduler_jobs;
SELECT SYSDATE FROM dual;