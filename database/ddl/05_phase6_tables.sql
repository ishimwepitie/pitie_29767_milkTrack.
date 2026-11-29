-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
-- database/ddl/05_phase6_tables.sql - HOLIDAYS, AUDIT_LOG and SYS_CONFIG (test date override)
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 PAGESIZE 60 SERVEROUTPUT ON
SHOW CON_NAME

CREATE TABLE holidays (
  holiday_id   NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  holiday_date DATE         CONSTRAINT nn_holidays_holiday_date NOT NULL,
  holiday_name VARCHAR2(60) CONSTRAINT nn_holidays_holiday_name NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_id) USING INDEX TABLESPACE milktrack_idx,
  CONSTRAINT uq_holidays_holiday_date UNIQUE (holiday_date) USING INDEX TABLESPACE milktrack_idx,
  CONSTRAINT ck_holidays_holiday_date CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE milktrack_data;

CREATE TABLE audit_log (
  audit_id      NUMBER(12) GENERATED ALWAYS AS IDENTITY,
  db_user       VARCHAR2(128) CONSTRAINT nn_audit_log_db_user NOT NULL,
  action_time   TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_log_action_time NOT NULL,
  table_name    VARCHAR2(30)  CONSTRAINT nn_audit_log_table_name NOT NULL,
  operation     VARCHAR2(10)  CONSTRAINT nn_audit_log_operation NOT NULL,
  result        VARCHAR2(7)   CONSTRAINT nn_audit_log_result NOT NULL,
  reason        VARCHAR2(200),
  rows_affected NUMBER,
  CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE milktrack_idx,
  CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED','DENIED'))
) TABLESPACE milktrack_data;

-- TEST_DATE empty = use the real date. Set it (YYYY-MM-DD) to simulate another day in tests.
CREATE TABLE sys_config (
  config_key   VARCHAR2(30)  CONSTRAINT nn_sys_config_config_key NOT NULL,
  config_value VARCHAR2(100),
  CONSTRAINT pk_sys_config PRIMARY KEY (config_key) USING INDEX TABLESPACE milktrack_idx
) TABLESPACE milktrack_data;

INSERT INTO sys_config (config_key, config_value) VALUES ('TEST_DATE', NULL);

INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'Heroes Day');
COMMIT;

SELECT holiday_id, TO_CHAR(holiday_date,'YYYY-MM-DD DY') AS holiday_date, holiday_name FROM holidays ORDER BY holiday_date;
SELECT * FROM sys_config;
SELECT table_name FROM user_tables WHERE table_name IN ('HOLIDAYS','AUDIT_LOG','SYS_CONFIG') ORDER BY 1;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;