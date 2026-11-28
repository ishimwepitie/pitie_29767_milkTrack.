-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- tests/11_phase5_tests.sql - tests every function, procedure and the package; records expected vs actual
-- All test data is rolled back at the end, then the results are saved in table plsql_test_log.
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 220 PAGESIZE 100 SERVEROUTPUT ON
SHOW CON_NAME

BEGIN EXECUTE IMMEDIATE 'DROP TABLE plsql_test_log PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE TABLE plsql_test_log (
  test_no     NUMBER,
  subprogram  VARCHAR2(30),
  category    VARCHAR2(12),
  input_desc  VARCHAR2(80),
  expected    VARCHAR2(40),
  actual      VARCHAR2(60),
  result      VARCHAR2(4));

DECLARE
  TYPE t_rec IS RECORD (sub VARCHAR2(30), cat VARCHAR2(12), inp VARCHAR2(80),
                        exp_val VARCHAR2(40), act_val VARCHAR2(60), res VARCHAR2(4));
  TYPE t_tab IS TABLE OF t_rec INDEX BY PLS_INTEGER;
  v_log  t_tab;
  v_no   PLS_INTEGER := 0;
  v_act  VARCHAR2(200);
  v_base VARCHAR2(200);
  v_fid  farmers.farmer_id%TYPE;
  v_phone farmers.phone%TYPE;
  d_a    milk_deliveries.delivery_id%TYPE;
  d_b    milk_deliveries.delivery_id%TYPE;
  d_c    milk_deliveries.delivery_id%TYPE;
  v_inactive collection_centres.centre_id%TYPE;
  v_grade  quality_tests.grade%TYPE;
  v_status milk_deliveries.status%TYPE;
  v_amount payments.amount%TYPE;
  v_paid   NUMBER;
  v_n      NUMBER;

  PROCEDURE rec(p_sub VARCHAR2, p_cat VARCHAR2, p_inp VARCHAR2, p_exp VARCHAR2, p_act VARCHAR2) IS
  BEGIN
    v_no := v_no + 1;
    v_log(v_no).sub := p_sub;  v_log(v_no).cat := p_cat;  v_log(v_no).inp := p_inp;
    v_log(v_no).exp_val := p_exp;  v_log(v_no).act_val := SUBSTR(p_act, 1, 60);
    v_log(v_no).res := CASE WHEN p_exp = p_act THEN 'PASS' ELSE 'FAIL' END;
  END rec;

  FUNCTION counts RETURN VARCHAR2 IS
    v VARCHAR2(200);
  BEGIN
    SELECT (SELECT COUNT(*) FROM collection_centres) || '/' || (SELECT COUNT(*) FROM farmers) || '/' ||
           (SELECT COUNT(*) FROM payment_rates) || '/' || (SELECT COUNT(*) FROM milk_deliveries) || '/' ||
           (SELECT COUNT(*) FROM quality_tests) || '/' || (SELECT COUNT(*) FROM payments)
      INTO v FROM dual;
    RETURN v;
  END counts;
BEGIN
  v_base := counts;     -- row counts before any test

  ---------------------------------------------------------------- FUNCTIONS
  rec('fn_is_valid_phone','Normal','0788000001','Y', fn_is_valid_phone('0788000001'));
  rec('fn_is_valid_phone','Edge','10 digits (minimum)','Y', fn_is_valid_phone('0788123456'));
  rec('fn_is_valid_phone','Edge','15 digits (maximum)','Y', fn_is_valid_phone('078812345678901'));
  rec('fn_is_valid_phone','Edge','9 digits (too short)','N', fn_is_valid_phone('078812345'));
  rec('fn_is_valid_phone','Edge','16 digits (too long)','N', fn_is_valid_phone('0788123456789012'));
  rec('fn_is_valid_phone','Invalid','letters abc12345678','N', fn_is_valid_phone('abc12345678'));
  rec('fn_is_valid_phone','Invalid','NULL','N', fn_is_valid_phone(NULL));

  rec('fn_get_rate','Normal','high, today','500', TO_CHAR(fn_get_rate('high')));
  rec('fn_get_rate','Normal','medium, today','400', TO_CHAR(fn_get_rate('medium')));
  rec('fn_get_rate','Edge','HIGH in capitals','500', TO_CHAR(fn_get_rate('HIGH')));
  BEGIN v_act := TO_CHAR(fn_get_rate('gold')); EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('fn_get_rate','Invalid','grade gold','ORA-20003', v_act);
  BEGIN v_act := TO_CHAR(fn_get_rate('high', DATE '2020-01-01')); EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('fn_get_rate','Invalid','date before first price','ORA-20003', v_act);

  rec('fn_derive_grade','Normal','pH 6.6, all 4 good','high', fn_derive_grade(6.6,1,1,1,1));
  rec('fn_derive_grade','Edge','pH 6.5 (lower limit), all good','high', fn_derive_grade(6.5,1,1,1,1));
  rec('fn_derive_grade','Edge','pH 6.8 (upper limit), all good','high', fn_derive_grade(6.8,1,1,1,1));
  rec('fn_derive_grade','Edge','pH 6.4 (just outside), all good','medium', fn_derive_grade(6.4,1,1,1,1));
  rec('fn_derive_grade','Edge','3 of 4 good','medium', fn_derive_grade(6.6,1,1,1,0));
  rec('fn_derive_grade','Edge','2 of 4 good','low', fn_derive_grade(6.6,1,1,0,0));
  BEGIN v_act := fn_derive_grade(15,1,1,1,1); EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('fn_derive_grade','Invalid','pH 15','ORA-20005', v_act);
  BEGIN v_act := fn_derive_grade(6.6,NULL,1,1,1); EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('fn_derive_grade','Invalid','taste is NULL','ORA-20005', v_act);

  ---------------------------------------------------------------- sp_register_farmer
  v_phone := ' 0788-777-666 ';
  sp_register_farmer('Test Farmer', v_phone, 1, v_fid);
  rec('sp_register_farmer','Normal','phone " 0788-777-666 " (IN OUT cleaned)','0788777666', v_phone);
  rec('sp_register_farmer','Normal','farmer id returned (OUT)','Y', CASE WHEN v_fid IS NOT NULL THEN 'Y' ELSE 'N' END);
  v_phone := '0788777666';
  BEGIN sp_register_farmer('Dup Farmer', v_phone, 1, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_farmer','Invalid','duplicate phone','ORA-20002', v_act);
  v_phone := '123';
  BEGIN sp_register_farmer('Short Phone', v_phone, 1, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_farmer','Invalid','phone "123"','ORA-20001', v_act);
  v_phone := '0788555444';
  BEGIN sp_register_farmer('No Centre', v_phone, 999, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_farmer','Invalid','centre 999 missing','ORA-20006', v_act);
  BEGIN sp_register_farmer('   ', v_phone, 1, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_farmer','Invalid','blank name','ORA-20007', v_act);

  ---------------------------------------------------------------- sp_register_delivery
  sp_register_delivery(v_fid, 1, 100, SYSDATE, d_a);
  rec('sp_register_delivery','Normal','100 litres','Y', CASE WHEN d_a IS NOT NULL THEN 'Y' ELSE 'N' END);
  SELECT status INTO v_status FROM milk_deliveries WHERE delivery_id = d_a;
  rec('sp_register_delivery','Normal','status after registering','PENDING', v_status);
  sp_register_delivery(v_fid, 1, 5000, SYSDATE, d_b);
  rec('sp_register_delivery','Edge','5000 litres (maximum)','Y', CASE WHEN d_b IS NOT NULL THEN 'Y' ELSE 'N' END);
  sp_register_delivery(v_fid, 1, 50, SYSDATE, d_c);
  BEGIN sp_register_delivery(v_fid, 1, 5000.01, SYSDATE, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_delivery','Edge','5000.01 litres (just over)','ORA-20008', v_act);
  BEGIN sp_register_delivery(v_fid, 1, 0, SYSDATE, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_delivery','Edge','0 litres','ORA-20008', v_act);
  BEGIN sp_register_delivery(9999, 1, 10, SYSDATE, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_delivery','Invalid','farmer 9999 missing','ORA-20009', v_act);
  BEGIN sp_register_delivery(v_fid, 9999, 10, SYSDATE, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_delivery','Invalid','centre 9999 missing','ORA-20006', v_act);
  INSERT INTO collection_centres (centre_name, district, status) VALUES ('Test Inactive Centre', 'Test', 'INACTIVE')
    RETURNING centre_id INTO v_inactive;
  BEGIN sp_register_delivery(v_fid, v_inactive, 10, SYSDATE, v_n); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_register_delivery','Invalid','inactive centre','ORA-20010', v_act);

  ---------------------------------------------------------------- sp_record_quality_test
  -- Rollback proof: this call fails after the delivery was locked and the grade computed
  BEGIN sp_record_quality_test(d_b, 6.6, 150, 1,1,1,1, 200, v_grade, v_status); v_act := 'no error';
  EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_record_quality_test','Invalid','temperature 150','ORA-20013', v_act);
  SELECT COUNT(*) INTO v_n FROM quality_tests WHERE delivery_id = d_b;
  SELECT status INTO v_status FROM milk_deliveries WHERE delivery_id = d_b;
  rec('sp_record_quality_test','Rollback','after failed call: tests / status','0 / PENDING', v_n || ' / ' || v_status);
  BEGIN sp_record_quality_test(d_b, 15, 40, 1,1,1,1, 200, v_grade, v_status); v_act := 'no error';
  EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_record_quality_test','Invalid','pH 15','ORA-20005', v_act);
  BEGIN sp_record_quality_test(9999999, 6.6, 40, 1,1,1,1, 200, v_grade, v_status); v_act := 'no error';
  EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_record_quality_test','Invalid','delivery 9999999 missing','ORA-20004', v_act);

  sp_record_quality_test(d_a, 6.6, 40, 1,1,1,1, 200, v_grade, v_status);
  rec('sp_record_quality_test','Normal','all good, pH 6.6 (grade OUT)','high', v_grade);
  rec('sp_record_quality_test','Normal','delivery status OUT','ACCEPTED', v_status);
  sp_record_quality_test(d_c, 6.0, 40, 0,0,0,0, 200, v_grade, v_status);
  rec('sp_record_quality_test','Normal','all bad (grade OUT)','low', v_grade);
  rec('sp_record_quality_test','Normal','low grade status OUT','REJECTED', v_status);
  BEGIN sp_record_quality_test(d_a, 6.6, 40, 1,1,1,1, 200, v_grade, v_status); v_act := 'no error';
  EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_record_quality_test','Invalid','delivery already tested','ORA-20011', v_act);
  sp_record_quality_test(d_b, 6.6, 40, 1,1,1,0, 200, v_grade, v_status);
  rec('sp_record_quality_test','Edge','3 of 4 good (grade OUT)','medium', v_grade);

  ---------------------------------------------------------------- sp_process_payment + fn_calc_payment
  rec('fn_calc_payment','Normal','delivery A (100 L x 500)','50000', TO_CHAR(fn_calc_payment(d_a)));
  rec('fn_calc_payment','Edge','rejected delivery C','0', TO_CHAR(fn_calc_payment(d_c)));
  BEGIN v_act := TO_CHAR(fn_calc_payment(9999999)); EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('fn_calc_payment','Invalid','delivery 9999999 missing','ORA-20004', v_act);

  sp_process_payment(d_a, v_amount);
  rec('sp_process_payment','Normal','pay delivery A (amount OUT)','50000', TO_CHAR(v_amount));
  BEGIN sp_process_payment(d_a, v_amount); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_process_payment','Invalid','pay delivery A again','ORA-20015', v_act);
  BEGIN sp_process_payment(d_c, v_amount); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_process_payment','Invalid','rejected delivery C','ORA-20014', v_act);
  BEGIN sp_process_payment(9999999, v_amount); v_act := 'no error'; EXCEPTION WHEN OTHERS THEN v_act := 'ORA' || SQLCODE; END;
  rec('sp_process_payment','Invalid','delivery 9999999 missing','ORA-20004', v_act);

  ---------------------------------------------------------------- package (cursor + BULK COLLECT + FORALL)
  pkg_milktrack_ops.sp_pay_pending_batch(FALSE, v_paid);
  rec('pkg_milktrack_ops','Normal','batch pays unpaid accepted (only B)','1', TO_CHAR(v_paid));
  SELECT amount INTO v_amount FROM payments WHERE delivery_id = d_b;
  rec('pkg_milktrack_ops','Normal','amount of B (5000 L x 400)','2000000', TO_CHAR(v_amount));
  pkg_milktrack_ops.sp_pay_pending_batch(FALSE, v_paid);
  rec('pkg_milktrack_ops','Edge','run again: nothing left to pay','0', TO_CHAR(v_paid));

  ---------------------------------------------------------------- Rollback proof for the whole session
  ROLLBACK;
  rec('Transaction','Rollback','row counts after ROLLBACK equal start', v_base, counts);

  FOR i IN 1 .. v_no LOOP
    INSERT INTO plsql_test_log VALUES (i, v_log(i).sub, v_log(i).cat, v_log(i).inp, v_log(i).exp_val, v_log(i).act_val, v_log(i).res);
  END LOOP;
  COMMIT;
END;
/

COLUMN subprogram FORMAT A24
COLUMN category   FORMAT A9
COLUMN input_desc FORMAT A42
COLUMN expected   FORMAT A14
COLUMN actual     FORMAT A14
SELECT test_no, subprogram, category, input_desc, expected, actual, result FROM plsql_test_log ORDER BY test_no;
SELECT result, COUNT(*) AS total FROM plsql_test_log GROUP BY result;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;