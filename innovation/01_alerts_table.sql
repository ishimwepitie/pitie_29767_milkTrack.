-- Name: ISHIMWE Pitie | Student ID: 29767 | Group: B | Project: MilkTrack
CONNECT pitie_admin/pitie@//192.168.56.1:1521/b_29767_pitie_milktrack_db
SET LINESIZE 200 SERVEROUTPUT ON
SHOW CON_NAME

CREATE TABLE alerts (
  alert_id    NUMBER GENERATED ALWAYS AS IDENTITY,
  alert_date  DATE          DEFAULT SYSDATE NOT NULL,
  alert_type  VARCHAR2(30)  NOT NULL,
  farmer_id   NUMBER(10),
  centre_id   NUMBER(10),
  message     VARCHAR2(300) NOT NULL,
  status      VARCHAR2(10)  DEFAULT 'OPEN' NOT NULL,
  CONSTRAINT pk_alerts PRIMARY KEY (alert_id) USING INDEX TABLESPACE milktrack_idx,
  CONSTRAINT ck_alerts_type CHECK (alert_type IN ('INACTIVE_FARMER','LOW_QUALITY_CENTRE','UNPAID_DELIVERY')),
  CONSTRAINT ck_alerts_status CHECK (status IN ('OPEN','CLOSED')),
  CONSTRAINT fk_alerts_farmers FOREIGN KEY (farmer_id) REFERENCES farmers(farmer_id) ON DELETE CASCADE,
  CONSTRAINT fk_alerts_centres FOREIGN KEY (centre_id) REFERENCES collection_centres(centre_id) ON DELETE CASCADE
) TABLESPACE milktrack_data;

DESC alerts
SELECT SYSDATE FROM dual;