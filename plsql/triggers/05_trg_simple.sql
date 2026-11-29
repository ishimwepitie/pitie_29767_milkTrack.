-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/05_trg_simple.sql - three simple statement-level triggers (farmers, quality_tests, payments)
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE TRIGGER trg_farmers_rule
BEFORE INSERT OR UPDATE OR DELETE ON farmers
BEGIN
  sp_enforce_day_rule('FARMERS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_farmers_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_quality_tests_rule
BEFORE INSERT OR UPDATE OR DELETE ON quality_tests
BEGIN
  sp_enforce_day_rule('QUALITY_TESTS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_quality_tests_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_payments_rule
BEFORE INSERT OR UPDATE OR DELETE ON payments
BEGIN
  sp_enforce_day_rule('PAYMENTS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_payments_rule;
/
SHOW ERRORS