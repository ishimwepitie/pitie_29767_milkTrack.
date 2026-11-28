-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/procedures/01_sp_register_farmer.sql - adds a farmer; cleans the phone (IN OUT); returns the id (OUT)
-- No COMMIT inside: the calling program commits (see plsql/README.md, question 5).
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PROCEDURE sp_register_farmer (
  p_full_name IN     farmers.full_name%TYPE,
  p_phone     IN OUT farmers.phone%TYPE,       -- comes in as typed, goes out cleaned
  p_centre_id IN     farmers.centre_id%TYPE,
  p_farmer_id OUT    farmers.farmer_id%TYPE) IS
  e_invalid_phone  EXCEPTION;
  e_centre_missing EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_centre_missing, -2291);   -- parent key (centre) not found
BEGIN
  SAVEPOINT sp_reg_farmer;

  IF TRIM(p_full_name) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Farmer name is required');
  END IF;

  p_phone := REGEXP_REPLACE(p_phone, '[^0-9]', '');   -- remove spaces, +, dashes
  IF fn_is_valid_phone(p_phone) = 'N' THEN
    RAISE e_invalid_phone;
  END IF;

  INSERT INTO farmers (full_name, phone, centre_id)
  VALUES (TRIM(p_full_name), p_phone, p_centre_id)
  RETURNING farmer_id INTO p_farmer_id;
EXCEPTION
  WHEN e_invalid_phone THEN
    ROLLBACK TO sp_reg_farmer;
    RAISE_APPLICATION_ERROR(-20001, 'Phone number must contain 10 to 15 digits');
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_reg_farmer;
    RAISE_APPLICATION_ERROR(-20002, 'Phone number ' || p_phone || ' is already registered');
  WHEN e_centre_missing THEN
    ROLLBACK TO sp_reg_farmer;
    RAISE_APPLICATION_ERROR(-20006, 'Centre ' || p_centre_id || ' does not exist');
  WHEN OTHERS THEN
    ROLLBACK TO sp_reg_farmer;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in sp_register_farmer: ' || SQLERRM);
END sp_register_farmer;
/
SHOW ERRORS