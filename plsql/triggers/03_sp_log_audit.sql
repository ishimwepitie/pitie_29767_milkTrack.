-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/03_sp_log_audit.sql - writes to AUDIT_LOG in its own transaction so a denied attempt is still saved
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PROCEDURE sp_log_audit (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE,
  p_result    IN audit_log.result%TYPE,
  p_reason    IN audit_log.reason%TYPE DEFAULT NULL,
  p_rows      IN audit_log.rows_affected%TYPE DEFAULT NULL) IS
  PRAGMA AUTONOMOUS_TRANSACTION;   -- its COMMIT does not touch the caller's transaction, and the caller's ROLLBACK does not remove this row
BEGIN
  INSERT INTO audit_log (db_user, table_name, operation, result, reason, rows_affected)
  VALUES (SYS_CONTEXT('USERENV','SESSION_USER'), p_table, p_operation, p_result, p_reason, p_rows);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20021, 'Could not write the audit log: ' || SQLERRM);
END sp_log_audit;
/
SHOW ERRORS