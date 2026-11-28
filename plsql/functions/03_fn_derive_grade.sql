-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/functions/03_fn_derive_grade.sql - calculation: grade from the test results
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE FUNCTION fn_derive_grade (
  p_ph        IN quality_tests.ph%TYPE,
  p_taste     IN quality_tests.taste%TYPE,
  p_odor      IN quality_tests.odor%TYPE,
  p_fat       IN quality_tests.fat%TYPE,
  p_turbidity IN quality_tests.turbidity%TYPE)
RETURN quality_tests.grade%TYPE IS
  v_good PLS_INTEGER;
BEGIN
  IF p_ph IS NULL OR p_taste IS NULL OR p_odor IS NULL OR p_fat IS NULL OR p_turbidity IS NULL THEN
    RAISE_APPLICATION_ERROR(-20005, 'All test values are required to decide the grade');
  END IF;
  IF p_ph < 0 OR p_ph > 14 THEN
    RAISE_APPLICATION_ERROR(-20005, 'pH ' || p_ph || ' is invalid: it must be between 0 and 14');
  END IF;

  v_good := p_taste + p_odor + p_fat + p_turbidity;   -- how many of the 4 checks are good

  IF v_good = 4 AND p_ph BETWEEN pkg_milktrack_ops.c_ph_min AND pkg_milktrack_ops.c_ph_max THEN
    RETURN 'high';
  ELSIF v_good >= pkg_milktrack_ops.c_min_good_tests THEN
    RETURN 'medium';
  ELSE
    RETURN 'low';
  END IF;
END fn_derive_grade;
/
SHOW ERRORS