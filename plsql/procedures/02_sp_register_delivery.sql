-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/procedures/02_sp_register_delivery.sql - records a milk delivery as PENDING; returns the id (OUT)
-- No COMMIT inside: the calling program commits (see plsql/README.md, question 5).
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
CREATE OR REPLACE PROCEDURE sp_register_delivery (
  p_farmer_id     IN  milk_deliveries.farmer_id%TYPE,
  p_centre_id     IN  milk_deliveries.centre_id%TYPE,
  p_litres        IN  milk_deliveries.litres%TYPE,
  p_delivery_date IN  milk_deliveries.delivery_date%TYPE DEFAULT SYSDATE,
  p_delivery_id   OUT milk_deliveries.delivery_id%TYPE) IS
  v_count         PLS_INTEGER;
  v_centre_status collection_centres.status%TYPE;
  e_invalid_litres EXCEPTION;
BEGIN
  SAVEPOINT sp_reg_delivery;

  IF p_litres IS NULL OR p_litres <= 0 OR p_litres > pkg_milktrack_ops.c_max_litres THEN
    RAISE e_invalid_litres;
  END IF;

  SELECT COUNT(*) INTO v_count FROM farmers WHERE farmer_id = p_farmer_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20009, 'Farmer ' || p_farmer_id || ' does not exist');
  END IF;

  BEGIN
    SELECT status INTO v_centre_status FROM collection_centres WHERE centre_id = p_centre_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20006, 'Centre ' || p_centre_id || ' does not exist');
  END;
  IF v_centre_status <> 'ACTIVE' THEN
    RAISE_APPLICATION_ERROR(-20010, 'Centre ' || p_centre_id || ' is not active');
  END IF;

  INSERT INTO milk_deliveries (farmer_id, centre_id, delivery_date, litres, status)
  VALUES (p_farmer_id, p_centre_id, NVL(p_delivery_date, SYSDATE), p_litres, pkg_milktrack_ops.c_status_pending)
  RETURNING delivery_id INTO p_delivery_id;
EXCEPTION
  WHEN e_invalid_litres THEN
    ROLLBACK TO sp_reg_delivery;
    RAISE_APPLICATION_ERROR(-20008, 'Litres must be more than 0 and at most ' || pkg_milktrack_ops.c_max_litres);
  WHEN OTHERS THEN
    ROLLBACK TO sp_reg_delivery;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in sp_register_delivery: ' || SQLERRM);
END sp_register_delivery;
/
SHOW ERRORS