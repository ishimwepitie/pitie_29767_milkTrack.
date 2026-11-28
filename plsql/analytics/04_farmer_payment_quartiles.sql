-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/analytics/04_farmer_payment_quartiles.sql
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
-- Business question: which farmers are in the top 25% of money received, and which in the bottom 25%?
-- Window function: NTILE(4) OVER (ORDER BY total_paid DESC)  (quartile 1 = highest earners)
-- Decision: reward top farmers; support or train the bottom quartile to improve quality and volume.
SELECT full_name, total_paid,
       NTILE(4) OVER (ORDER BY total_paid DESC) AS quartile
FROM (
  SELECT f.full_name, SUM(p.amount) AS total_paid
  FROM payments p
  JOIN farmers f ON f.farmer_id = p.farmer_id
  GROUP BY f.farmer_id, f.full_name)
ORDER BY total_paid DESC
FETCH FIRST 12 ROWS ONLY;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;