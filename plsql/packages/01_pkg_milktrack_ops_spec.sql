-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/packages/01_pkg_milktrack_ops_spec.sql - package specification (constants + public batch procedure). Body comes in a later step.
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PACKAGE pkg_milktrack_ops AS
  -- Business constants: change them here only, never inside the code
  c_ph_min          CONSTANT NUMBER       := 6.5;   -- best pH range for high grade
  c_ph_max          CONSTANT NUMBER       := 6.8;
  c_min_good_tests  CONSTANT PLS_INTEGER  := 3;     -- of taste, odor, fat, turbidity, for medium grade
  c_max_litres      CONSTANT NUMBER       := 5000;  -- same limit as ck_milk_deliveries_litres
  c_status_pending  CONSTANT VARCHAR2(10) := 'PENDING';
  c_status_accepted CONSTANT VARCHAR2(10) := 'ACCEPTED';
  c_status_rejected CONSTANT VARCHAR2(10) := 'REJECTED';

  -- Public: pays every accepted delivery that has no payment yet
  PROCEDURE sp_pay_pending_batch (p_commit IN BOOLEAN DEFAULT FALSE, p_paid OUT NUMBER);
END pkg_milktrack_ops;
/
SHOW ERRORS