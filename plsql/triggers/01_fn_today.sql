-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/01_fn_today.sql - today's date, or the test date if one is set in SYS_CONFIG
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE FUNCTION fn_today RETURN DATE IS
  v_value sys_config.config_value%TYPE;
BEGIN
  SELECT config_value INTO v_value FROM sys_config WHERE config_key = 'TEST_DATE';
  IF v_value IS NULL THEN
    RETURN TRUNC(SYSDATE);
  END IF;
  RETURN TO_DATE(v_value, 'YYYY-MM-DD');
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN TRUNC(SYSDATE);                       -- no config row: use the real date
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20020, 'TEST_DATE in SYS_CONFIG must look like YYYY-MM-DD');
END fn_today;
/
SHOW ERRORS