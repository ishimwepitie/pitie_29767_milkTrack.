-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- database/ddl/06_security_roles_users.sql - roles and users (least privilege)
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 100 SERVEROUTPUT ON
SHOW CON_NAME

BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('CLERK1','VIEWER1','AUDITOR1')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  FOR r IN (SELECT role FROM dba_roles WHERE role IN ('ROLE_MILK_CLERK','ROLE_MILK_VIEWER','ROLE_MILK_AUDITOR')) LOOP
    EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
  END LOOP;
END;
/

CREATE ROLE role_milk_clerk;
CREATE ROLE role_milk_viewer;
CREATE ROLE role_milk_auditor;

-- CLERK: reads data, adds and corrects deliveries, tests and farmers, runs the business procedures. No DELETE, no payments or rules tables.
GRANT CREATE SESSION TO role_milk_clerk;
GRANT SELECT ON collection_centres TO role_milk_clerk;
GRANT SELECT ON farmers            TO role_milk_clerk;
GRANT SELECT ON payment_rates      TO role_milk_clerk;
GRANT SELECT ON milk_deliveries    TO role_milk_clerk;
GRANT SELECT ON quality_tests      TO role_milk_clerk;
GRANT SELECT ON payments           TO role_milk_clerk;
GRANT INSERT, UPDATE ON farmers         TO role_milk_clerk;
GRANT INSERT, UPDATE ON milk_deliveries TO role_milk_clerk;
GRANT INSERT, UPDATE ON quality_tests   TO role_milk_clerk;
GRANT EXECUTE ON sp_register_farmer      TO role_milk_clerk;
GRANT EXECUTE ON sp_register_delivery    TO role_milk_clerk;
GRANT EXECUTE ON sp_record_quality_test  TO role_milk_clerk;
GRANT EXECUTE ON sp_process_payment      TO role_milk_clerk;
GRANT EXECUTE ON sp_find_farmer          TO role_milk_clerk;

-- VIEWER: reports only, through the views (no direct access to any table)
GRANT CREATE SESSION TO role_milk_viewer;
GRANT SELECT ON vw_delivery_report TO role_milk_viewer;
GRANT SELECT ON vw_centre_summary  TO role_milk_viewer;
GRANT SELECT ON vw_daily_litres    TO role_milk_viewer;

-- AUDITOR: reads the audit log and the holidays, can change nothing
GRANT CREATE SESSION TO role_milk_auditor;
GRANT SELECT ON audit_log TO role_milk_auditor;
GRANT SELECT ON holidays  TO role_milk_auditor;

CREATE USER clerk1   IDENTIFIED BY ClerkPass2026;
CREATE USER viewer1  IDENTIFIED BY ViewerPass2026;
CREATE USER auditor1 IDENTIFIED BY AuditorPass2026;
GRANT role_milk_clerk   TO clerk1;
GRANT role_milk_viewer  TO viewer1;
GRANT role_milk_auditor TO auditor1;

COLUMN grantee FORMAT A18
COLUMN granted_role FORMAT A20
COLUMN table_name FORMAT A22
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee IN ('CLERK1','VIEWER1','AUDITOR1') ORDER BY grantee;
SELECT grantee, table_name, privilege FROM dba_tab_privs WHERE grantee LIKE 'ROLE_MILK%' AND owner = 'PITIE_ADMIN' ORDER BY grantee, table_name, privilege;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;