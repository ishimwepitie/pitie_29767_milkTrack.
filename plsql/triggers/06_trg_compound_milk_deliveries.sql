-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/06_trg_compound_milk_deliveries.sql - compound trigger: check before, count rows, one audit entry after
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE TRIGGER trg_milk_deliveries_rule
FOR INSERT OR UPDATE OR DELETE ON milk_deliveries
COMPOUND TRIGGER
  -- These variables live for the whole statement and are shared by all sections below
  v_op   VARCHAR2(10);
  v_rows PLS_INTEGER := 0;

  BEFORE STATEMENT IS
  BEGIN
    v_op   := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    v_rows := 0;
    -- Denied days are logged and blocked here; allowed days are logged later, with the row count
    sp_enforce_day_rule('MILK_DELIVERIES', v_op, p_log_allowed => FALSE);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    v_rows := v_rows + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    sp_log_audit('MILK_DELIVERIES', v_op, 'ALLOWED', 'Weekend that is not a holiday', v_rows);
  END AFTER STATEMENT;
END trg_milk_deliveries_rule;
/
SHOW ERRORS