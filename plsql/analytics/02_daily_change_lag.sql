-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/analytics/02_daily_change_lag.sql
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
-- Business question: how did the litres collected each day change compared with the day before?
-- Window function: LAG() OVER (ORDER BY delivery_date)
-- Decision: a big drop signals a problem (road, rain, rejected batches) that needs follow-up.
SELECT delivery_date, total_litres,
       LAG(total_litres) OVER (ORDER BY delivery_date) AS previous_day_litres,
       total_litres - LAG(total_litres) OVER (ORDER BY delivery_date) AS change_litres,
       ROUND(100 * (total_litres - LAG(total_litres) OVER (ORDER BY delivery_date))
             / NULLIF(LAG(total_litres) OVER (ORDER BY delivery_date), 0), 1) AS change_pct
FROM vw_daily_litres
ORDER BY delivery_date
FETCH FIRST 15 ROWS ONLY;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;