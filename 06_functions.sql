-- 06_functions.sql
-- FUNCTIONS and STORED PROCEDURES for the Patient Record System.
-- FUNCTION  = a saved piece of code that GIVES BACK a value or a table. Called with SELECT.
-- PROCEDURE = a saved piece of code that DOES a job (insert, update). Called with CALL.
-- Safe to run again (CREATE OR REPLACE).

-- ---------------------------------------------------------------------
-- FUNCTION 1: age of a patient from their id.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_patient_age(p_patient_id INTEGER)
RETURNS INTEGER AS $$
DECLARE
    v_dob DATE;
BEGIN
    SELECT date_of_birth INTO v_dob FROM patients WHERE id = p_patient_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Patient % does not exist', p_patient_id;
    END IF;
    RETURN DATE_PART('year', AGE(v_dob))::INTEGER;
END;
$$ LANGUAGE plpgsql;

-- ---------------------------------------------------------------------
-- FUNCTION 2: the medical history of a patient, newest first (returns a table).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_patient_history(p_patient_id INTEGER)
RETURNS TABLE (date_created DATE, diagnosis TEXT, treatment TEXT) AS $$
BEGIN
    RETURN QUERY
    SELECT m.date_created, m.diagnosis, m.treatment
    FROM medical_records m
    WHERE m.patient_id = p_patient_id
    ORDER BY m.date_created DESC;
END;
$$ LANGUAGE plpgsql;

-- ---------------------------------------------------------------------
-- PROCEDURE 1: book an appointment, with checks.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_book_appointment(
    p_patient_id INTEGER, p_doctor_id INTEGER, p_date DATE)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM patients WHERE id = p_patient_id) THEN
        RAISE EXCEPTION 'Patient % does not exist', p_patient_id;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM doctors WHERE id = p_doctor_id) THEN
        RAISE EXCEPTION 'Doctor % does not exist', p_doctor_id;
    END IF;
    IF p_date < CURRENT_DATE THEN
        RAISE EXCEPTION 'Cannot book an appointment in the past (%)', p_date;
    END IF;
    INSERT INTO appointments (patient_id, doctor_id, appointment_date)
    VALUES (p_patient_id, p_doctor_id, p_date);
    RAISE NOTICE 'Appointment booked for patient % on %', p_patient_id, p_date;
END;
$$;

-- ---------------------------------------------------------------------
-- PROCEDURE 2: mark an appointment as Completed.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_complete_appointment(p_appointment_id INTEGER)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE appointments SET status = 'Completed' WHERE id = p_appointment_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Appointment % does not exist', p_appointment_id;
    END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- TRY THEM: select ONE line and press F5. (Run in this order.)
-- The two ERROR lines at the end are commented out so that running the whole file works.
-- To show an error: select the line, press Ctrl+/ to remove the --, then press F5.
-- ---------------------------------------------------------------------
SELECT fn_patient_age(1);                          -- age of patient 1
SELECT * FROM fn_patient_history(1);               -- history of patient 1
CALL sp_book_appointment(1, 2, '2026-12-30');      -- books a new appointment
SELECT * FROM v_appointment_details WHERE patient = 'Aminata Kamara';   -- see it (needs 04_views.sql)
CALL sp_complete_appointment(1);                   -- appointment 1 becomes Completed
-- CALL sp_book_appointment(999, 2, '2026-12-30');    -- ERROR on purpose: patient 999 does not exist
-- CALL sp_book_appointment(1, 2, '2020-01-01');      -- ERROR on purpose: date in the past
