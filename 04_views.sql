-- 04_views.sql
-- VIEWS for the Patient Record System.
-- A view is a saved query. It works like a virtual table: you write the long query
-- once, then just run SELECT * FROM view_name; every time.
-- Running this whole file is safe: it can be run again and again.

DROP VIEW IF EXISTS v_upcoming_appointments;   -- this one depends on View 1, so it goes first
DROP VIEW IF EXISTS v_appointment_details;
DROP VIEW IF EXISTS v_patient_summary;
DROP VIEW IF EXISTS v_doctor_workload;

-- View 1: appointments with real names (the 3-table JOIN from Q7, saved).
CREATE VIEW v_appointment_details AS
SELECT a.id AS appointment_id,
       p.name AS patient,
       d.name AS doctor,
       d.specialization,
       a.appointment_date,
       a.status
FROM appointments a
JOIN patients p ON p.id = a.patient_id
JOIN doctors  d ON d.id = a.doctor_id;

-- View 2: one line per patient. The national ID is MASKED (privacy, like the app does).
CREATE VIEW v_patient_summary AS
SELECT p.id,
       p.name,
       DATE_PART('year', AGE(p.date_of_birth))::INT AS age,
       p.blood_group,
       '****' || RIGHT(p.national_id, 2) AS national_id_masked,
       (SELECT COUNT(*) FROM appointments a WHERE a.patient_id = p.id) AS appointments,
       (SELECT COUNT(*) FROM medical_records m WHERE m.patient_id = p.id) AS records
FROM patients p;

-- View 3: how busy is each doctor?
CREATE VIEW v_doctor_workload AS
SELECT d.id,
       d.name AS doctor,
       d.specialization,
       COUNT(a.id) AS total_appointments,
       COUNT(a.id) FILTER (WHERE a.status = 'Scheduled') AS scheduled,
       COUNT(a.id) FILTER (WHERE a.status = 'Completed') AS completed,
       COUNT(a.id) FILTER (WHERE a.status = 'Cancelled') AS cancelled
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.id
GROUP BY d.id, d.name, d.specialization;

-- View 4: only the appointments still waiting to happen.
CREATE VIEW v_upcoming_appointments AS
SELECT patient, doctor, specialization, appointment_date
FROM v_appointment_details          -- a view can use another view
WHERE status = 'Scheduled'
ORDER BY appointment_date;

-- ---------------------------------------------------------------------
-- TRY THEM: select ONE line and press F5.
-- ---------------------------------------------------------------------
SELECT * FROM v_appointment_details;
SELECT * FROM v_patient_summary;
SELECT * FROM v_doctor_workload;
SELECT * FROM v_upcoming_appointments;
