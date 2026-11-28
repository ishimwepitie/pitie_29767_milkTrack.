-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/procedures/04_sp_process_payment.sql - pays one ACCEPTED delivery; returns the amount (OUT)
-- No COMMIT inside: the calling program commits (see plsql/README.md, question 5).
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PROCEDURE sp_process_payment (
  p_delivery_id IN  payments.delivery_id%TYPE,
  p_amount      OUT payments.amount%TYPE) IS
  v_farmer_id    milk_deliveries.farmer_id%TYPE;
  v_status       milk_deliveries.status%TYPE;
  v_paid         PLS_INTEGER;
  e_not_accepted EXCEPTION;
  e_already_paid EXCEPTION;
BEGIN
  SAVEPOINT sp_process_pay;

  BEGIN
    SELECT farmer_id, status INTO v_farmer_id, v_status
      FROM milk_deliveries
     WHERE delivery_id = p_delivery_id
       FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20004, 'Delivery ' || p_delivery_id || ' does not exist');
  END;

  IF v_status <> pkg_milktrack_ops.c_status_accepted THEN
    RAISE e_not_accepted;
  END IF;

  SELECT COUNT(*) INTO v_paid FROM payments WHERE delivery_id = p_delivery_id;
  IF v_paid > 0 THEN
    RAISE e_already_paid;
  END IF;

  p_amount := fn_calc_payment(p_delivery_id);

  INSERT INTO payments (delivery_id, farmer_id, amount, payment_date)
  VALUES (p_delivery_id, v_farmer_id, p_amount, SYSDATE);
EXCEPTION
  WHEN e_not_accepted THEN
    ROLLBACK TO sp_process_pay;
    RAISE_APPLICATION_ERROR(-20014, 'Delivery ' || p_delivery_id || ' is ' || v_status || ' and cannot be paid');
  WHEN e_already_paid OR DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_process_pay;
    RAISE_APPLICATION_ERROR(-20015, 'Delivery ' || p_delivery_id || ' is already paid');
  WHEN OTHERS THEN
    ROLLBACK TO sp_process_pay;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in sp_process_payment: ' || SQLERRM);
END sp_process_payment;
/
SHOW ERRORS