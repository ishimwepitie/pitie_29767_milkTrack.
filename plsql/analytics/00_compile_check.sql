-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/00_compile_check.sql - proof that every object compiled (question 7)
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
COLUMN object_name FORMAT A30
COLUMN object_type FORMAT A15
PROMPT === Objects (expect 10: 1 package, 1 package body, 4 functions, 4 procedures, all VALID) ===
SELECT object_type, object_name, status FROM user_objects
 WHERE object_type IN ('PACKAGE','PACKAGE BODY','FUNCTION','PROCEDURE')
 ORDER BY object_type, object_name;
PROMPT === Invalid objects in the schema (expect 0) ===
SELECT COUNT(*) AS invalid_objects FROM user_objects WHERE status <> 'VALID';
PROMPT === Compilation errors (expect no rows) ===
SELECT name, type, line, text FROM user_errors ORDER BY name, sequence;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;