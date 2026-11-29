-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- trace/15_trace_tx2.sql - TRANSACTION 2: big multi-row transaction (update 1059 rows + report over 5 tables) with SQL Trace
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON VERIFY OFF
SHOW CON_NAME
HOST if not exist C:\milktrack\trace mkdir C:\milktrack\trace

UPDATE sys_config SET config_value = '2026-12-12' WHERE config_key = 'TEST_DATE';
COMMIT;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'MILK_TX2';
COLUMN tracefile NEW_VALUE tf
COLUMN tracefile FORMAT A120
SELECT value AS tracefile FROM v$diag_info WHERE name = 'Default Trace File';

EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);

UPDATE milk_deliveries SET status = status;

SELECT centre_name, COUNT(*) AS deliveries, SUM(litres) AS litres, SUM(amount) AS paid
  FROM vw_delivery_report GROUP BY centre_name ORDER BY centre_name;

ROLLBACK;

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;

UPDATE sys_config SET config_value = NULL WHERE config_key = 'TEST_DATE';
COMMIT;

PROMPT Trace file: &tf
HOST tkprof "&tf" C:\milktrack\trace\tx2_tkprof.txt sys=no sort=prsela,exeela,fchela
HOST dir C:\milktrack\trace
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;