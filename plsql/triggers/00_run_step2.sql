-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/00_run_step2.sql - creates the date function, the holiday view and the audit logger, then checks them
@C:\milktrack\plsql\triggers\01_fn_today.sql
@C:\milktrack\plsql\triggers\02_fn_check_day.sql
@C:\milktrack\plsql\triggers\03_sp_log_audit.sql

PROMPT === Upcoming-month holidays with the real date ===
SELECT TO_CHAR(holiday_date,'YYYY-MM-DD DY') AS holiday_date, holiday_name FROM vw_upcoming_holidays ORDER BY holiday_date;

PROMPT === Real date ===
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS today, fn_check_day AS day_status FROM dual;

PROMPT === Test date Monday 2026-12-14 (expect WEEKDAY) ===
UPDATE sys_config SET config_value = '2026-12-14' WHERE config_key = 'TEST_DATE';
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS today, fn_check_day AS day_status FROM dual;

PROMPT === Test date Saturday 2026-12-12 (expect OPEN) ===
UPDATE sys_config SET config_value = '2026-12-12' WHERE config_key = 'TEST_DATE';
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS today, fn_check_day AS day_status FROM dual;

PROMPT === Test date Saturday 2026-12-26 Boxing Day (expect HOLIDAY) ===
UPDATE sys_config SET config_value = '2026-12-26' WHERE config_key = 'TEST_DATE';
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS today, fn_check_day AS day_status FROM dual;

PROMPT === Year end: test date Sunday 2026-12-27, the window must reach January 2027 ===
UPDATE sys_config SET config_value = '2026-12-27' WHERE config_key = 'TEST_DATE';
SELECT TO_CHAR(holiday_date,'YYYY-MM-DD DY') AS holiday_date, holiday_name FROM vw_upcoming_holidays ORDER BY holiday_date;

-- back to the real date
UPDATE sys_config SET config_value = NULL WHERE config_key = 'TEST_DATE';
COMMIT;
SELECT config_key, NVL(config_value,'(real date)') AS config_value FROM sys_config;
SELECT object_name, object_type, status FROM user_objects WHERE object_name IN ('FN_TODAY','FN_CHECK_DAY','SP_LOG_AUDIT','VW_UPCOMING_HOLIDAYS') ORDER BY 1;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;