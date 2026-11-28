-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/analytics/01_rank_farmers_by_centre.sql
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
-- Business question: who are the top 3 milk suppliers in each centre?
-- Window function: RANK() OVER (PARTITION BY centre ORDER BY litres DESC)
-- Decision: which farmers to reward, keep close, or visit first in each centre.
SELECT centre_name, full_name, total_litres, rank_in_centre
FROM (
  SELECT c.centre_name, f.full_name, SUM(d.litres) AS total_litres,
         RANK() OVER (PARTITION BY c.centre_id ORDER BY SUM(d.litres) DESC) AS rank_in_centre
  FROM milk_deliveries d
  JOIN farmers f            ON f.farmer_id = d.farmer_id
  JOIN collection_centres c ON c.centre_id = d.centre_id
  GROUP BY c.centre_id, c.centre_name, f.farmer_id, f.full_name)
WHERE rank_in_centre <= 3
ORDER BY centre_name, rank_in_centre;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;