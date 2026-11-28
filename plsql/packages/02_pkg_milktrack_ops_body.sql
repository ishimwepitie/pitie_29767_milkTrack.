-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/packages/02_pkg_milktrack_ops_body.sql - package body: explicit cursor + BULK COLLECT + FORALL + private function
-- No COMMIT unless the caller asks for it with p_commit (see plsql/README.md, question 5).
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME

CREATE OR REPLACE PACKAGE BODY pkg_milktrack_ops AS

  -- PRIVATE: used only inside this package, hidden from other users
  FUNCTION fn_batch_amount (
    p_litres IN milk_deliveries.litres%TYPE,
    p_grade  IN quality_tests.grade%TYPE)
  RETURN payments.amount%TYPE IS
  BEGIN
    RETURN ROUND(p_litres * fn_get_rate(p_grade, SYSDATE), 2);
  END fn_batch_amount;

  -- PUBLIC: pays every ACCEPTED delivery that has no payment, 500 rows at a time
  PROCEDURE sp_pay_pending_batch (
    p_commit IN  BOOLEAN DEFAULT FALSE,
    p_paid   OUT NUMBER) IS

    c_batch_size CONSTANT PLS_INTEGER := 500;

    CURSOR cur_unpaid IS
      SELECT d.delivery_id, d.farmer_id, d.litres, q.grade
        FROM milk_deliveries d
        JOIN quality_tests q ON q.delivery_id = d.delivery_id
       WHERE d.status = c_status_accepted
         AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.delivery_id = d.delivery_id);

    TYPE t_id_tab     IS TABLE OF milk_deliveries.delivery_id%TYPE;
    TYPE t_farmer_tab IS TABLE OF milk_deliveries.farmer_id%TYPE;
    TYPE t_litres_tab IS TABLE OF milk_deliveries.litres%TYPE;
    TYPE t_grade_tab  IS TABLE OF quality_tests.grade%TYPE;
    TYPE t_amount_tab IS TABLE OF payments.amount%TYPE;

    v_ids     t_id_tab;
    v_farmers t_farmer_tab;
    v_litres  t_litres_tab;
    v_grades  t_grade_tab;
    v_amounts t_amount_tab := t_amount_tab();
  BEGIN
    SAVEPOINT sp_pay_batch;
    p_paid := 0;

    OPEN cur_unpaid;
    LOOP
      FETCH cur_unpaid BULK COLLECT INTO v_ids, v_farmers, v_litres, v_grades LIMIT c_batch_size;
      EXIT WHEN v_ids.COUNT = 0;

      v_amounts.DELETE;
      v_amounts.EXTEND(v_ids.COUNT);
      FOR i IN 1 .. v_ids.COUNT LOOP
        v_amounts(i) := fn_batch_amount(v_litres(i), v_grades(i));
      END LOOP;

      FORALL i IN 1 .. v_ids.COUNT                       -- one bulk insert per batch
        INSERT INTO payments (delivery_id, farmer_id, amount, payment_date)
        VALUES (v_ids(i), v_farmers(i), v_amounts(i), SYSDATE);

      p_paid := p_paid + v_ids.COUNT;
    END LOOP;
    CLOSE cur_unpaid;

    IF p_commit THEN
      COMMIT;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      IF cur_unpaid%ISOPEN THEN CLOSE cur_unpaid; END IF;
      ROLLBACK TO sp_pay_batch;
      p_paid := 0;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in sp_pay_pending_batch: ' || SQLERRM);
  END sp_pay_pending_batch;

END pkg_milktrack_ops;
/
SHOW ERRORS