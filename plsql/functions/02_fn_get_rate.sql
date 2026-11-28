-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/functions/02_fn_get_rate.sql - lookup: price per litre of a grade on a date
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE FUNCTION fn_get_rate (
  p_grade IN payment_rates.grade%TYPE,
  p_date  IN payment_rates.effective_date%TYPE DEFAULT SYSDATE)
RETURN payment_rates.price_per_litre%TYPE IS
  v_price payment_rates.price_per_litre%TYPE;
BEGIN
  SELECT price_per_litre
    INTO v_price
    FROM payment_rates
   WHERE grade = LOWER(p_grade)
     AND effective_date = (SELECT MAX(effective_date)
                             FROM payment_rates
                            WHERE grade = LOWER(p_grade)
                              AND effective_date <= p_date);
  RETURN v_price;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20003, 'No price found for grade "' || p_grade || '" on ' || TO_CHAR(p_date,'YYYY-MM-DD'));
END fn_get_rate;
/
SHOW ERRORS