-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/analytics/03_running_total_by_centre.sql
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
-- Business question: how many litres has each centre collected so far, day after day?
-- Window function: SUM() OVER (PARTITION BY centre ORDER BY date) = running total
-- Decision: plan transport, storage and cooling capacity for each centre.
SELECT centre_name, delivery_date, day_litres,
       SUM(day_litres) OVER (PARTITION BY centre_id ORDER BY delivery_date) AS running_total_litres
FROM (
  SELECT c.centre_id, c.centre_name, d.delivery_date, SUM(d.litres) AS day_litres
  FROM milk_deliveries d
  JOIN collection_centres c ON c.centre_id = d.centre_id
  GROUP BY c.centre_id, c.centre_name, d.delivery_date)
ORDER BY centre_name, delivery_date
FETCH FIRST 20 ROWS ONLY;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;