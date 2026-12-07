-- 07_triggers.sql
-- TRIGGERS for the Patient Record System.
-- A trigger is code that runs BY ITSELF when something happens in a table
-- (an INSERT, UPDATE or DELETE). Nobody has to call it. It is used for automatic
-- rules and for keeping a history of what happened.
-- Safe to run again.

-- ---------------------------------------------------------------------
-- A new table to remember what happened (an "audit log").
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_log (
    id         SERIAL PRIMARY KEY,
    table_name VARCHAR(30) NOT NULL,
    action     VARCHAR(30) NOT NULL,
    details    TEXT,
    logged_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------------
-- TRIGGER 1: when a patient is DELETED, write it in the audit log.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_log_patient_delete() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_log (table_name, action, details)
    VALUES ('patients', 'DELETE', 'Deleted patient #' || OLD.id || ' (' || OLD.name || ')');
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS log_patient_delete ON patients;
CREATE TRIGGER log_patient_delete
AFTER DELETE ON patients
FOR EACH ROW EXECUTE FUNCTION trg_log_patient_delete();

-- ---------------------------------------------------------------------
-- TRIGGER 2: when an appointment's status CHANGES:
--   * block it if someone tries to re-open a Completed or Cancelled appointment
--   * otherwise write the change in the audit log
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_check_appointment_status() RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status IN ('Completed', 'Cancelled') AND NEW.status = 'Scheduled' THEN
        RAISE EXCEPTION 'Appointment % is already %, it cannot be scheduled again',
                        OLD.id, OLD.status;
    END IF;
    INSERT INTO audit_log (table_name, action, details)
    VALUES ('appointments', 'STATUS CHANGE',
            'Appointment #' || OLD.id || ': ' || OLD.status || ' -> ' || NEW.status);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS check_appointment_status ON appointments;
CREATE TRIGGER check_appointment_status
BEFORE UPDATE ON appointments
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION trg_check_appointment_status();

-- ---------------------------------------------------------------------
-- TRIGGER 3: clean the national ID automatically (remove spaces, CAPITAL letters),
-- so "sl 123" and "SL123" are never saved as two different IDs.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_clean_national_id() RETURNS TRIGGER AS $$
BEGIN
    NEW.national_id := UPPER(REPLACE(TRIM(NEW.national_id), ' ', ''));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS clean_national_id ON patients;
CREATE TRIGGER clean_national_id
BEFORE INSERT OR UPDATE ON patients
FOR EACH ROW EXECUTE FUNCTION trg_clean_national_id();

-- ---------------------------------------------------------------------
-- TRY THEM: select ONE line and press F5. Run in this order.
-- ---------------------------------------------------------------------

-- Trigger 3: type the ID badly on purpose (small letters and a space).
INSERT INTO patients (name, phone, date_of_birth, national_id, blood_group)
VALUES ('Trigger Test', '076000000', '2000-01-01', ' sl 777 ', 'O+');
SELECT name, national_id FROM patients WHERE name = 'Trigger Test';   -- it became SL777

-- Trigger 2: complete an appointment, then try to re-open it.
UPDATE appointments SET status = 'Completed' WHERE id = 5;
-- UPDATE appointments SET status = 'Scheduled' WHERE id = 5;       -- ERROR on purpose (select this line, press Ctrl+/ to remove the --, then F5)

-- Trigger 1: delete the test patient.
DELETE FROM patients WHERE name = 'Trigger Test';

-- See what the triggers wrote in the log.
SELECT * FROM audit_log ORDER BY id;
