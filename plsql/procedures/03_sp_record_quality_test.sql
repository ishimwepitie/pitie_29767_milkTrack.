V-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/procedures/03_sp_record_quality_test.sql - saves a test, sets grade (OUT) and delivery status (OUT) as one unit
-- No COMMIT inside: the calling program commits (see plsql/README.md, question 5).
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PROCEDURE sp_record_quality_test (
  p_delivery_id IN  quality_tests.delivery_id%TYPE,
  p_ph          IN  quality_tests.ph%TYPE,
  p_temperature IN  quality_tests.temperature%TYPE,
  p_taste       IN  quality_tests.taste%TYPE,
  p_odor        IN  quality_tests.odor%TYPE,
  p_fat         IN  quality_tests.fat%TYPE,
  p_turbidity   IN  quality_tests.turbidity%TYPE,
  p_colour      IN  quality_tests.colour%TYPE,
  p_grade       OUT quality_tests.grade%TYPE,
  p_status      OUT milk_deliveries.status%TYPE) IS
  v_status       milk_deliveries.status%TYPE;
  e_not_pending  EXCEPTION;
  e_check_failed EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_check_failed, -2290);     -- check constraint violated
BEGIN
  SAVEPOINT sp_record_test;

  BEGIN
    SELECT status INTO v_status
      FROM milk_deliveries
     WHERE delivery_id = p_delivery_id
       FOR UPDATE;                                   -- lock the delivery while we work
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20004, 'Delivery ' || p_delivery_id || ' does not exist');
  END;

  IF v_status <> pkg_milktrack_ops.c_status_pending THEN
    RAISE e_not_pending;
  END IF;

  p_grade := fn_derive_grade(p_ph, p_taste, p_odor, p_fat, p_turbidity);

  -- Both statements succeed together or neither stays
  INSERT INTO quality_tests (delivery_id, ph, temperature, taste, odor, fat, turbidity, colour, grade)
  VALUES (p_delivery_id, p_ph, p_temperature, p_taste, p_odor, p_fat, p_turbidity, p_colour, p_grade);

  p_status := CASE WHEN p_grade = 'low' THEN pkg_milktrack_ops.c_status_rejected
                   ELSE pkg_milktrack_ops.c_status_accepted END;

  UPDATE milk_deliveries SET status = p_status WHERE delivery_id = p_delivery_id;
EXCEPTION
  WHEN e_not_pending THEN
    ROLLBACK TO sp_record_test;
    RAISE_APPLICATION_ERROR(-20011, 'Delivery ' || p_delivery_id || ' was already tested (status ' || v_status || ')');
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_record_test;
    RAISE_APPLICATION_ERROR(-20012, 'Delivery ' || p_delivery_id || ' already has a quality test');
  WHEN e_check_failed THEN
    ROLLBACK TO sp_record_test;
    RAISE_APPLICATION_ERROR(-20013, 'A test value is outside the allowed range (temperature 0-100, colour 0-255, taste/odor/fat/turbidity 0 or 1)');
  WHEN OTHERS THEN
    ROLLBACK TO sp_record_test;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in sp_record_quality_test: ' || SQLERRM);
END sp_record_quality_test;
/
SHOW ERRORS