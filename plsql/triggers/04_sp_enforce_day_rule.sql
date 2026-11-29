-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/04_sp_enforce_day_rule.sql - shared rule check used by every trigger: logs the attempt, blocks forbidden days
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PROCEDURE sp_enforce_day_rule (
  p_table       IN audit_log.table_name%TYPE,
  p_operation   IN audit_log.operation%TYPE,
  p_log_allowed IN BOOLEAN DEFAULT TRUE) IS
  v_day   VARCHAR2(10) := fn_check_day;
  v_today DATE         := fn_today;
  v_text  VARCHAR2(30) := TO_CHAR(v_today, 'YYYY-MM-DD DY', 'NLS_DATE_LANGUAGE=ENGLISH');
BEGIN
  IF v_day = 'OPEN' THEN
    IF p_log_allowed THEN
      sp_log_audit(p_table, p_operation, 'ALLOWED', 'Weekend that is not a holiday (' || v_text || ')');
    END IF;
    RETURN;
  END IF;

  -- Denied: log first (autonomous transaction, so the row survives the cancelled change), then stop the statement
  IF v_day = 'WEEKDAY' THEN
    sp_log_audit(p_table, p_operation, 'DENIED', 'Weekday (' || v_text || ')');
    RAISE_APPLICATION_ERROR(-20030, p_operation || ' on ' || p_table ||
      ' is not allowed on weekdays (Monday to Friday). Today is ' || v_text || '. Try again on Saturday or Sunday.');
  ELSE
    sp_log_audit(p_table, p_operation, 'DENIED', 'Public holiday (' || v_text || ')');
    RAISE_APPLICATION_ERROR(-20031, p_operation || ' on ' || p_table ||
      ' is not allowed on public holidays. Today is ' || v_text || ' and it is a holiday.');
  END IF;
END sp_enforce_day_rule;
/
SHOW ERRORS