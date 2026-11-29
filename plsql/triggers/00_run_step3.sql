-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- plsql/triggers/00_run_step3.sql - creates the rule procedure and all four triggers
@C:\milktrack\plsql\triggers\04_sp_enforce_day_rule.sql
@C:\milktrack\plsql\triggers\05_trg_simple.sql
@C:\milktrack\plsql\triggers\06_trg_compound_milk_deliveries.sql

COLUMN trigger_name FORMAT A28
COLUMN table_name FORMAT A18
COLUMN trigger_type FORMAT A20
COLUMN triggering_event FORMAT A26
SELECT trigger_name, table_name, trigger_type, triggering_event, status FROM user_triggers ORDER BY trigger_name;
SELECT name, type, line, text FROM user_errors ORDER BY name, sequence;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;