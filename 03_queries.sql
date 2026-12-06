-- 03_queries.sql
-- SQL queries for the Patient Record System (Database Systems project).
--
-- HOW TO USE IN pgAdmin: pgAdmin only shows the result of the LAST query when a file
-- has many queries. So select ONE query with the mouse (from SELECT to the semicolon)
-- and press F5. Only the selected text runs.

-- =====================================================================
-- PART A: READING DATA (SELECT)
-- =====================================================================

-- Q1. Show every patient.
SELECT * FROM patients;

-- Q2. Show only some columns, sorted by name (ORDER BY).
SELECT name, phone, blood_group
FROM patients
ORDER BY name;

-- Q3. Filter with WHERE: patients with blood group O+.
SELECT name, phone
FROM patients
WHERE blood_group = 'O+';

-- Q4. Search with LIKE: names that contain "ma" (any capital letters).
SELECT id, name
FROM patients
WHERE name ILIKE '%ma%';

-- Q5. Filter by date: patients born after 2005 (children and teenagers).
SELECT name, date_of_birth
FROM patients
WHERE date_of_birth > '2005-01-01'
ORDER BY date_of_birth;

-- Q6. Calculate the age of each patient (a calculated column).
SELECT name, DATE_PART('year', AGE(date_of_birth)) AS age
FROM patients
ORDER BY age DESC;

-- Q7. JOIN: appointments with the real names instead of ID numbers.
SELECT a.id, p.name AS patient, d.name AS doctor, d.specialization,
       a.appointment_date, a.status
FROM appointments a
JOIN patients p ON p.id = a.patient_id
JOIN doctors  d ON d.id = a.doctor_id
ORDER BY a.appointment_date;

-- Q8. JOIN + WHERE: all appointments of one patient.
SELECT p.name, d.name AS doctor, a.appointment_date, a.status
FROM appointments a
JOIN patients p ON p.id = a.patient_id
JOIN doctors  d ON d.id = a.doctor_id
WHERE p.name = 'Aminata Kamara';

-- Q9. GROUP BY + COUNT: how many appointments does each doctor have?
SELECT d.name AS doctor, d.specialization, COUNT(a.id) AS appointments
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.id
GROUP BY d.id, d.name, d.specialization
ORDER BY appointments DESC;

-- Q10. GROUP BY: how many patients have each blood group?
SELECT blood_group, COUNT(*) AS patients
FROM patients
GROUP BY blood_group
ORDER BY patients DESC;

-- Q11. HAVING: patients who have more than one appointment.
SELECT p.name, COUNT(a.id) AS appointments
FROM patients p
JOIN appointments a ON a.patient_id = p.id
GROUP BY p.id, p.name
HAVING COUNT(a.id) > 1;

-- Q12. LEFT JOIN: patients who have NO medical record yet.
SELECT p.name
FROM patients p
LEFT JOIN medical_records m ON m.patient_id = p.id
WHERE m.id IS NULL;

-- Q13. Subquery: patients that have at least one scheduled appointment.
SELECT name
FROM patients
WHERE id IN (SELECT patient_id FROM appointments WHERE status = 'Scheduled');

-- Q14. Medical history of one patient (JOIN + ORDER BY newest first).
SELECT p.name, m.date_created, m.diagnosis, m.treatment
FROM medical_records m
JOIN patients p ON p.id = m.patient_id
WHERE p.name = 'Aminata Kamara'
ORDER BY m.date_created DESC;

-- Q15. Most common diagnoses (GROUP BY + ORDER BY + LIMIT).
SELECT diagnosis, COUNT(*) AS cases
FROM medical_records
GROUP BY diagnosis
ORDER BY cases DESC, diagnosis
LIMIT 3;

-- Q16. Appointment status summary: how many of each status?
SELECT status, COUNT(*) AS total
FROM appointments
GROUP BY status;

-- =====================================================================
-- PART B: CHANGING DATA (INSERT, UPDATE, DELETE)
-- Run these one at a time, in this order. The test patient is removed at the end,
-- so the sample data is back to normal.
-- =====================================================================

-- Q17. INSERT a new patient.
INSERT INTO patients (name, phone, date_of_birth, national_id, blood_group)
VALUES ('Test Patient', '076000000', '1999-09-09', 'SL999999', 'A+');

-- Q18. UPDATE: change the phone number of the test patient.
UPDATE patients
SET phone = '077111111'
WHERE national_id = 'SL999999';

-- Q19. Check the change.
SELECT * FROM patients WHERE national_id = 'SL999999';

-- Q20. Book an appointment for the test patient (uses a subquery to find the id).
INSERT INTO appointments (patient_id, doctor_id, appointment_date)
VALUES ((SELECT id FROM patients WHERE national_id = 'SL999999'), 1, '2026-12-20');

-- Q21. DELETE the test patient. Its appointment is deleted too (ON DELETE CASCADE).
DELETE FROM patients WHERE national_id = 'SL999999';

-- Q22. Check that the appointment is gone as well (the answer must be 14).
SELECT COUNT(*) AS appointments_left FROM appointments;
