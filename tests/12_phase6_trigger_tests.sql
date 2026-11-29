-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- tests/12_phase6_trigger_tests.sql - weekday, weekend and holiday tests (the date is simulated with SYS_CONFIG)
-- Errors on the DENIED tests are expected: they are the proof that the rule works.
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 220 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME

PROMPT ================= TEST 1: WEEKDAY (Monday 2026-12-14): INSERT, UPDATE, DELETE must be DENIED =================
UPDATE sys_config SET config_value = '2026-12-14' WHERE config_key = 'TEST_DATE';
COMMIT;
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS simulated_today, fn_check_day AS day_status FROM dual;

PROMPT --- INSERT on FARMERS (simple trigger) ---
INSERT INTO farmers (full_name, phone, centre_id) VALUES ('Trigger Test', '0788999001', 1);
PROMPT --- UPDATE on MILK_DELIVERIES (compound trigger) ---
UPDATE milk_deliveries SET litres = litres WHERE delivery_id = 1;
PROMPT --- DELETE on PAYMENTS (simple trigger) ---
DELETE FROM payments WHERE delivery_id = 1;
PROMPT --- UPDATE on QUALITY_TESTS (simple trigger) ---
UPDATE quality_tests SET ph = ph WHERE test_id = 1;

PROMPT ================= TEST 2: WEEKEND (Saturday 2026-12-12): changes must be ALLOWED =================
UPDATE sys_config SET config_value = '2026-12-12' WHERE config_key = 'TEST_DATE';
COMMIT;
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS simulated_today, fn_check_day AS day_status FROM dual;
INSERT INTO farmers (full_name, phone, centre_id) VALUES ('Trigger Test', '0788999001', 1);
UPDATE milk_deliveries SET litres = litres WHERE delivery_id = 1;
ROLLBACK;
PROMPT (the test changes were rolled back; the audit rows stay because they are written in their own transaction)

PROMPT ================= TEST 3: HOLIDAY (Saturday 2026-12-26, Boxing Day): INSERT must be DENIED =================
UPDATE sys_config SET config_value = '2026-12-26' WHERE config_key = 'TEST_DATE';
COMMIT;
SELECT TO_CHAR(fn_today,'YYYY-MM-DD DY','NLS_DATE_LANGUAGE=ENGLISH') AS simulated_today, fn_check_day AS day_status FROM dual;
INSERT INTO farmers (full_name, phone, centre_id) VALUES ('Trigger Test', '0788999001', 1);

PROMPT ================= Back to the real date =================
UPDATE sys_config SET config_value = NULL WHERE config_key = 'TEST_DATE';
COMMIT;

PROMPT ================= AUDIT LOG: every attempt, allowed or denied, with the user name =================
COLUMN db_user FORMAT A12
COLUMN table_name FORMAT A16
COLUMN reason FORMAT A46
SELECT audit_id, db_user, TO_CHAR(action_time,'YYYY-MM-DD HH24:MI:SS') AS action_time, table_name, operation, result, reason, rows_affected
  FROM audit_log ORDER BY audit_id;
SELECT result, COUNT(*) AS attempts FROM audit_log GROUP BY result;
SELECT COUNT(*) AS farmers_still_50 FROM farmers;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;