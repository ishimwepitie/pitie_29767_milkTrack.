-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/functions/01_fn_is_valid_phone.sql - validation: is the phone number acceptable?
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE FUNCTION fn_is_valid_phone (p_phone IN farmers.phone%TYPE)
RETURN VARCHAR2 IS
BEGIN
  -- Same rule as ck_farmers_phone: 10 to 15 digits only. Returns 'Y' or 'N'.
  IF p_phone IS NOT NULL AND REGEXP_LIKE(p_phone, '^[0-9]{10,15}$') THEN
    RETURN 'Y';
  END IF;
  RETURN 'N';
END fn_is_valid_phone;
/
SHOW ERRORS