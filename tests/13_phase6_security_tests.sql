-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- tests/13_phase6_security_tests.sql - access control tests and SQL injection tests
-- Errors on the "BLOCKED" tests are expected: they are the proof that the protection works.
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
-- Simulate a Saturday so the weekday rule does not hide the privilege tests
UPDATE sys_config SET config_value = '2026-12-12' WHERE config_key = 'TEST_DATE';
COMMIT;

PROMPT ================= CLERK1 (role_milk_clerk) =================
CONNECT clerk1/ClerkPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW USER
SHOW CON_NAME
PROMPT --- allowed: read farmers ---
SELECT COUNT(*) AS farmers FROM pitie_admin.farmers;
PROMPT --- allowed: insert a delivery (Saturday) ---
INSERT INTO pitie_admin.milk_deliveries (farmer_id, centre_id, litres) VALUES (1, 1, 25);
ROLLBACK;
PROMPT --- BLOCKED: delete a farmer (no DELETE privilege, expect ORA-01031) ---
DELETE FROM pitie_admin.farmers WHERE farmer_id = 50;
PROMPT --- BLOCKED: change the test date (no access to SYS_CONFIG, expect ORA-00942) ---
UPDATE pitie_admin.sys_config SET config_value = NULL;
PROMPT --- BLOCKED: read the audit log (expect ORA-00942) ---
SELECT COUNT(*) FROM pitie_admin.audit_log;

PROMPT ================= VIEWER1 (role_milk_viewer) =================
CONNECT viewer1/ViewerPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW USER
PROMPT --- BLOCKED: read a table (expect ORA-00942) ---
SELECT COUNT(*) FROM pitie_admin.farmers;
PROMPT --- allowed: read a report view ---
SELECT centre_name, total_deliveries, total_litres FROM pitie_admin.vw_centre_summary ORDER BY centre_name;

PROMPT ================= AUDITOR1 (role_milk_auditor) =================
CONNECT auditor1/AuditorPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW USER
PROMPT --- allowed: read the audit log ---
SELECT db_user, table_name, operation, result FROM pitie_admin.audit_log ORDER BY audit_id DESC FETCH FIRST 5 ROWS ONLY;
PROMPT --- BLOCKED: tamper with the audit log (expect ORA-01031) ---
INSERT INTO pitie_admin.audit_log (db_user, table_name, operation, result) VALUES ('FAKE', 'FARMERS', 'INSERT', 'ALLOWED');
DELETE FROM pitie_admin.audit_log;

PROMPT ================= SQL INJECTION (as CLERK1) =================
CONNECT clerk1/ClerkPass2026@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SHOW USER
PROMPT --- A: the DANGEROUS way (text glued into the SQL): the attack works, it returns every farmer ---
DECLARE
  v_input VARCHAR2(100) := 'zzz'' OR ''1''=''1';
  v_count NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM pitie_admin.farmers WHERE full_name = ''' || v_input || '''' INTO v_count;
  DBMS_OUTPUT.PUT_LINE('UNSAFE concatenation returned ' || v_count || ' rows for input: ' || v_input);
END;
/
PROMPT --- B: the SAME attack against sp_find_farmer (bind variable): it fails, 0 rows ---
DECLARE
  rc SYS_REFCURSOR; v_id NUMBER; v_name VARCHAR2(80); v_phone VARCHAR2(15); n NUMBER := 0;
BEGIN
  pitie_admin.sp_find_farmer('zzz'' OR ''1''=''1', 'FULL_NAME', rc);
  LOOP FETCH rc INTO v_id, v_name, v_phone; EXIT WHEN rc%NOTFOUND; n := n + 1; END LOOP;
  CLOSE rc;
  DBMS_OUTPUT.PUT_LINE('SAFE procedure returned ' || n || ' rows for the attack text (attack failed)');
END;
/
PROMPT --- C: a normal search still works (Farmer 04 matches 10 farmers) ---
DECLARE
  rc SYS_REFCURSOR; v_id NUMBER; v_name VARCHAR2(80); v_phone VARCHAR2(15); n NUMBER := 0;
BEGIN
  pitie_admin.sp_find_farmer('Farmer 04', 'FULL_NAME', rc);
  LOOP FETCH rc INTO v_id, v_name, v_phone; EXIT WHEN rc%NOTFOUND; n := n + 1; END LOOP;
  CLOSE rc;
  DBMS_OUTPUT.PUT_LINE('Normal search returned ' || n || ' rows');
END;
/
PROMPT --- D: injection through the sort column is refused (expect ORA-20040) ---
DECLARE
  rc SYS_REFCURSOR;
BEGIN
  pitie_admin.sp_find_farmer('Farmer', 'full_name; DROP TABLE farmers', rc);
END;
/

PROMPT ================= Back to the owner: restore the real date, show what CLERK1 did =================
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
UPDATE sys_config SET config_value = NULL WHERE config_key = 'TEST_DATE';
COMMIT;
SELECT audit_id, db_user, table_name, operation, result, rows_affected FROM audit_log WHERE db_user = 'CLERK1' ORDER BY audit_id;
SELECT COUNT(*) AS farmers_still_50 FROM farmers;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;