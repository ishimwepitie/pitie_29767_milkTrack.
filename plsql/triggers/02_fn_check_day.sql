-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/02_fn_check_day.sql - view of the upcoming-month holidays + function WEEKDAY / HOLIDAY / OPEN
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME
-- Holidays inside the "upcoming month" window: from today to the last day of next month.
-- ADD_MONTHS and LAST_DAY roll over automatically (December -> January of the next year).
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_id, holiday_date, holiday_name
  FROM holidays
 WHERE holiday_date BETWEEN fn_today AND LAST_DAY(ADD_MONTHS(fn_today, 1));

CREATE OR REPLACE FUNCTION fn_check_day RETURN VARCHAR2 IS
  v_today DATE := fn_today;
  v_count PLS_INTEGER;
BEGIN
  -- Monday to Friday are closed for changes (day name in English, whatever the session language)
  IF TO_CHAR(v_today, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') IN ('MON','TUE','WED','THU','FRI') THEN
    RETURN 'WEEKDAY';
  END IF;

  SELECT COUNT(*) INTO v_count FROM vw_upcoming_holidays WHERE holiday_date = v_today;
  IF v_count > 0 THEN
    RETURN 'HOLIDAY';
  END IF;

  RETURN 'OPEN';                                  -- weekend that is not a holiday
END fn_check_day;
/
SHOW ERRORS