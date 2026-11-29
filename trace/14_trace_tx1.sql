-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- trace/14_trace_tx1.sql - TRANSACTION 1: small OLTP transaction (register delivery, test it, pay it) with SQL Trace
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON VERIFY OFF
SHOW CON_NAME
HOST if not exist C:\milktrack\trace mkdir C:\milktrack\trace

-- simulate a Saturday so the weekday rule allows the changes
UPDATE sys_config SET config_value = '2026-12-12' WHERE config_key = 'TEST_DATE';
COMMIT;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'MILK_TX1';
COLUMN tracefile NEW_VALUE tf
COLUMN tracefile FORMAT A120
SELECT value AS tracefile FROM v$diag_info WHERE name = 'Default Trace File';

EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);

DECLARE
  v_delivery milk_deliveries.delivery_id%TYPE;
  v_grade    quality_tests.grade%TYPE;
  v_status   milk_deliveries.status%TYPE;
  v_amount   payments.amount%TYPE;
BEGIN
  sp_register_delivery(1, 1, 80, SYSDATE, v_delivery);
  sp_record_quality_test(v_delivery, 6.6, 40, 1, 1, 1, 1, 200, v_grade, v_status);
  sp_process_payment(v_delivery, v_amount);
  DBMS_OUTPUT.PUT_LINE('Delivery ' || v_delivery || ': grade ' || v_grade || ', status ' || v_status || ', paid ' || v_amount);
END;
/
ROLLBACK;

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;

UPDATE sys_config SET config_value = NULL WHERE config_key = 'TEST_DATE';
COMMIT;

PROMPT Trace file: &tf
HOST tkprof "&tf" C:\milktrack\trace\tx1_tkprof.txt sys=no sort=prsela,exeela,fchela
HOST dir C:\milktrack\trace
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;