-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 SERVEROUTPUT ON
SHOW CON_NAME

CREATE OR REPLACE PROCEDURE sp_generate_alerts (
  p_days_inactive IN PLS_INTEGER DEFAULT 30,
  p_low_threshold IN PLS_INTEGER DEFAULT 5,
  p_unpaid_days   IN PLS_INTEGER DEFAULT 7
) IS
  v_today DATE := TRUNC(fn_today);
  v_n1 PLS_INTEGER; v_n2 PLS_INTEGER; v_n3 PLS_INTEGER;
BEGIN
  -- Rule 1: farmers with no delivery in the last p_days_inactive days
  INSERT INTO alerts (alert_type, farmer_id, centre_id, message)
  SELECT 'INACTIVE_FARMER', f.farmer_id, f.centre_id,
         f.full_name || ' has not delivered milk for ' || p_days_inactive || ' days'
  FROM farmers f
  WHERE NOT EXISTS (SELECT 1 FROM milk_deliveries d
                    WHERE d.farmer_id = f.farmer_id
                      AND d.delivery_date >= v_today - p_days_inactive)
    AND NOT EXISTS (SELECT 1 FROM alerts a
                    WHERE a.alert_type = 'INACTIVE_FARMER'
                      AND a.farmer_id = f.farmer_id AND a.status = 'OPEN');
  v_n1 := SQL%ROWCOUNT;

  -- Rule 2: centres with many low-grade tests in the last 30 days
  INSERT INTO alerts (alert_type, centre_id, message)
  SELECT 'LOW_QUALITY_CENTRE', x.centre_id,
         'Centre ' || x.centre_name || ' had ' || x.n || ' low-grade tests in the last 30 days'
  FROM (SELECT c.centre_id, c.centre_name, COUNT(*) n
        FROM quality_tests q
        JOIN milk_deliveries d ON d.delivery_id = q.delivery_id
        JOIN collection_centres c ON c.centre_id = d.centre_id
        WHERE q.grade = 'low' AND d.delivery_date >= v_today - 30
        GROUP BY c.centre_id, c.centre_name
        HAVING COUNT(*) >= p_low_threshold) x
  WHERE NOT EXISTS (SELECT 1 FROM alerts a
                    WHERE a.alert_type = 'LOW_QUALITY_CENTRE'
                      AND a.centre_id = x.centre_id AND a.status = 'OPEN');
  v_n2 := SQL%ROWCOUNT;

  -- Rule 3: accepted deliveries still unpaid after p_unpaid_days days
  INSERT INTO alerts (alert_type, farmer_id, centre_id, message)
  SELECT 'UNPAID_DELIVERY', d.farmer_id, d.centre_id,
         'Delivery ' || d.delivery_id || ' is unpaid after ' || p_unpaid_days || ' days'
  FROM milk_deliveries d
  WHERE d.status = 'ACCEPTED'
    AND d.delivery_date <= v_today - p_unpaid_days
    AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.delivery_id = d.delivery_id)
    AND NOT EXISTS (SELECT 1 FROM alerts a
                    WHERE a.alert_type = 'UNPAID_DELIVERY'
                      AND a.message LIKE 'Delivery ' || d.delivery_id || ' %'
                      AND a.status = 'OPEN');
  v_n3 := SQL%ROWCOUNT;

  COMMIT;  -- allowed here: this is the top-level job procedure, not a business step
  DBMS_OUTPUT.PUT_LINE('Alerts created: inactive=' || v_n1 ||
                       ', low quality=' || v_n2 || ', unpaid=' || v_n3);
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20050, 'sp_generate_alerts failed: ' || SQLERRM);
END sp_generate_alerts;
/
SHOW ERRORS

EXEC sp_generate_alerts
SELECT alert_type, COUNT(*) AS total FROM alerts GROUP BY alert_type;
SELECT SYSDATE FROM dual;