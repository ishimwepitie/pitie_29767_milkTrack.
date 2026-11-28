-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/functions/04_fn_calc_payment.sql - calculation: amount owed for one delivery
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE FUNCTION fn_calc_payment (
  p_delivery_id IN milk_deliveries.delivery_id%TYPE,
  p_pay_date    IN DATE DEFAULT SYSDATE)
RETURN payments.amount%TYPE IS
  v_litres milk_deliveries.litres%TYPE;
  v_status milk_deliveries.status%TYPE;
  v_grade  quality_tests.grade%TYPE;
BEGIN
  SELECT d.litres, d.status, q.grade
    INTO v_litres, v_status, v_grade
    FROM milk_deliveries d
    JOIN quality_tests q ON q.delivery_id = d.delivery_id
   WHERE d.delivery_id = p_delivery_id;

  IF v_status <> pkg_milktrack_ops.c_status_accepted THEN
    RETURN 0;                                   -- rejected or pending milk is not paid
  END IF;
  RETURN ROUND(v_litres * fn_get_rate(v_grade, p_pay_date), 2);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Delivery ' || p_delivery_id || ' does not exist or has no quality test');
END fn_calc_payment;
/
SHOW ERRORS