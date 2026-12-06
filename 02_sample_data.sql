-- 02_sample_data.sql
-- Sample data for the Patient Record System database.
-- WARNING: this script first EMPTIES the four tables, so it can be run again and again.
-- Run it in pgAdmin: Query Tool > open this file > press the Play button (F5).

BEGIN;

TRUNCATE medical_records, appointments, doctors, patients RESTART IDENTITY CASCADE;

-- ---------------------------------------------------------------- patients (10)
INSERT INTO patients (name, phone, date_of_birth, national_id, blood_group) VALUES
('Aminata Kamara',  '076123457', '2001-05-14', 'SL123456', 'O+'),
('Mohamed Bangura', '077123321', '1995-02-18', 'SL234321', 'A+'),
('Regi Conteh',     '073827889', '2008-04-29', 'SL345890', 'AB+'),
('Fatmata Sesay',   '072090229', '2009-10-10', 'SL456444', 'O-'),
('Ibrahim Turay',   '078441002', '1988-07-21', 'SL567102', 'B+'),
('Mariama Jalloh',  '079552310', '1992-12-03', 'SL678310', 'A-'),
('Abdul Koroma',    '075660114', '1979-09-30', 'SL789114', 'O+'),
('Hawa Kargbo',     '076990871', '2015-03-22', 'SL890871', 'B-'),
('Sorie Mansaray',  '077300455', '1966-01-15', 'SL901455', 'AB-'),
('Isatu Bah',       '088210936', '2000-06-08', 'SL012936', 'O+');

-- ---------------------------------------------------------------- doctors (5)
INSERT INTO doctors (name, phone, date_of_birth, specialization, license_no) VALUES
('Sesay',   '078555111', '1980-03-02', 'General Medicine', 'MD-2041'),
('Prince',  '077410631', '1973-08-29', 'Obstetrics',       'MD-2063'),
('Conteh',  '088180942', '1985-06-10', 'Paediatrics',      'MD-2052'),
('Kallon',  '076800123', '1977-11-19', 'Cardiology',       'MD-2077'),
('Fofanah', '079220456', '1982-04-05', 'Surgery',          'MD-2088');

-- ---------------------------------------------------------------- appointments (14)
INSERT INTO appointments (patient_id, doctor_id, appointment_date, status) VALUES
(1, 1, '2026-11-20', 'Scheduled'),
(2, 4, '2026-11-12', 'Completed'),
(3, 3, '2026-11-10', 'Completed'),
(4, 3, '2026-11-23', 'Cancelled'),
(5, 1, '2026-11-25', 'Scheduled'),
(6, 2, '2026-11-18', 'Completed'),
(7, 4, '2026-12-02', 'Scheduled'),
(8, 3, '2026-12-03', 'Scheduled'),
(9, 5, '2026-11-27', 'Scheduled'),
(10, 2, '2026-11-14', 'Completed'),
(1, 4, '2026-12-10', 'Scheduled'),
(2, 1, '2026-11-30', 'Scheduled'),
(5, 5, '2026-12-05', 'Scheduled'),
(7, 1, '2026-11-08', 'Completed');

-- ---------------------------------------------------------------- medical records (12)
INSERT INTO medical_records (patient_id, diagnosis, treatment, date_created) VALUES
(1, 'Malaria',               'Artemether-lumefantrine for 3 days', '2026-11-10'),
(3, 'Common cold',           'Rest and plenty of fluids',          '2026-11-10'),
(2, 'Hypertension',          'Amlodipine 5 mg daily; reduce salt', '2026-11-12'),
(10, 'Anaemia in pregnancy', 'Iron and folic acid supplements',    '2026-11-14'),
(6, 'Typhoid fever',         'Ciprofloxacin for 7 days',           '2026-11-18'),
(7, 'Type 2 diabetes',       'Metformin 500 mg twice daily',       '2026-11-08'),
(7, 'High blood pressure',   'Lifestyle advice and monthly check', '2026-11-20'),
(4, 'Asthma',                'Salbutamol inhaler when needed',     '2026-11-05'),
(8, 'Malaria',               'Artemether-lumefantrine for 3 days', '2026-11-22'),
(5, 'Back pain',             'Paracetamol and physiotherapy',      '2026-11-15'),
(9, 'Cataract',              'Referred for eye surgery',           '2026-11-17'),
(1, 'Headache',              'Paracetamol; drink more water',      '2026-11-24');

COMMIT;

-- ---------------------------------------------------------------- quick check
SELECT 'patients' AS table_name, COUNT(*) AS rows FROM patients
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'medical_records', COUNT(*) FROM medical_records;
