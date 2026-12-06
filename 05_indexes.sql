-- 05_indexes.sql
-- INDEXES for the Patient Record System.
-- An index is like the index at the back of a book: instead of reading every row
-- to find something, PostgreSQL jumps straight to it. Searches get faster.
-- PostgreSQL already makes indexes for PRIMARY KEY and UNIQUE columns (id, national_id,
-- license_no). Below we add the ones that help our own queries.
-- Safe to run again (IF NOT EXISTS).

-- 1. Foreign keys are used in every JOIN, but PostgreSQL does NOT index them by itself.
CREATE INDEX IF NOT EXISTS idx_appointments_patient ON appointments (patient_id);
CREATE INDEX IF NOT EXISTS idx_appointments_doctor  ON appointments (doctor_id);
CREATE INDEX IF NOT EXISTS idx_records_patient      ON medical_records (patient_id);

-- 2. Searching patients and doctors by name.
CREATE INDEX IF NOT EXISTS idx_patients_name ON patients (name);
CREATE INDEX IF NOT EXISTS idx_doctors_name  ON doctors (name);

-- 3. Appointments are often filtered or sorted by date.
CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments (appointment_date);

-- 4. Partial index: only the appointments still 'Scheduled' (smaller and faster).
CREATE INDEX IF NOT EXISTS idx_appointments_scheduled
    ON appointments (appointment_date) WHERE status = 'Scheduled';

-- ---------------------------------------------------------------------
-- SEE THEM: select this line and press F5 to list all indexes.
-- ---------------------------------------------------------------------
SELECT tablename, indexname
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- ---------------------------------------------------------------------
-- PROVE IT WORKS: EXPLAIN shows HOW PostgreSQL runs a query.
-- Our tables are tiny, so PostgreSQL normally ignores indexes. We switch off
-- "reading every row" for this test only, so you can see the index being used.
-- Select the 3 lines below TOGETHER and press F5. Look for "Index Scan" in the result.
-- ---------------------------------------------------------------------
SET enable_seqscan = off;
EXPLAIN SELECT * FROM patients WHERE name = 'Aminata Kamara';
RESET enable_seqscan;
