-- 08_transactions.sql
-- TRANSACTIONS for the Patient Record System.
-- A transaction groups several steps into ONE unit: either ALL steps succeed
-- or NONE of them happen.
--   BEGIN     = start the group
--   COMMIT    = save everything in the group
--   ROLLBACK  = cancel everything in the group, as if nothing happened
--
-- HOW TO RUN: each DEMO below is one block. Select the WHOLE block, from BEGIN to
-- COMMIT or ROLLBACK, and press F5. (Select all the lines of a block together.)

-- =====================================================================
-- DEMO 1: COMMIT. Register a new patient with a first appointment and a first
-- medical record. Three inserts that belong together.
-- =====================================================================
BEGIN;
INSERT INTO patients (name, phone, date_of_birth, national_id, blood_group)
VALUES ('Transaction Test', '076555555', '1995-05-05', 'SL555555', 'B+');

INSERT INTO appointments (patient_id, doctor_id, appointment_date)
VALUES ((SELECT id FROM patients WHERE national_id = 'SL555555'), 1, '2026-12-28');

INSERT INTO medical_records (patient_id, diagnosis, treatment)
VALUES ((SELECT id FROM patients WHERE national_id = 'SL555555'), 'Check-up', 'None needed');
COMMIT;

-- Check: the patient and everything linked to it is saved.
SELECT p.name, a.appointment_date, m.diagnosis
FROM patients p
JOIN appointments a ON a.patient_id = p.id
JOIN medical_records m ON m.patient_id = p.id
WHERE p.national_id = 'SL555555';

-- =====================================================================
-- DEMO 2: ROLLBACK. A big mistake that we cancel: delete ALL medical records,
-- look at the damage, then undo everything.
-- =====================================================================
BEGIN;
DELETE FROM medical_records;
SELECT COUNT(*) AS records_inside_transaction FROM medical_records;   -- 0 (the damage)
ROLLBACK;

-- Check: everything is back (13 = 12 original + 1 from Demo 1).
SELECT COUNT(*) AS records_after_rollback FROM medical_records;

-- =====================================================================
-- DEMO 3: a transaction that FAILS half-way. The first insert is fine, the second
-- one breaks the rule "national ID must be unique". We then ROLLBACK, so the first
-- good insert is cancelled too. All or nothing.
-- HOW: select from BEGIN to the SECOND insert and press F5 (the red error is expected,
-- the script stops there). Then select ONLY the ROLLBACK line and press F5.
-- =====================================================================
BEGIN;
INSERT INTO patients (name, phone, date_of_birth, national_id, blood_group)
VALUES ('Half Done', '076999999', '2000-02-02', 'SL888888', 'A-');
INSERT INTO patients (name, phone, date_of_birth, national_id, blood_group)
VALUES ('Duplicate ID', '076888888', '2000-03-03', 'SL555555', 'A-');   -- ERROR: SL555555 already exists
ROLLBACK;

-- Check: "Half Done" does not exist (0 rows).
SELECT * FROM patients WHERE name = 'Half Done';

-- =====================================================================
-- DEMO 4: SAVEPOINT. Cancel only the last step, keep the earlier one.
-- =====================================================================
BEGIN;
UPDATE patients SET phone = '077000001' WHERE national_id = 'SL555555';
SAVEPOINT after_phone;
UPDATE patients SET blood_group = 'O-' WHERE national_id = 'SL555555';
ROLLBACK TO after_phone;          -- cancels only the blood group change
COMMIT;                           -- the phone change is saved

-- Check: phone is 077000001 and the blood group is still B+.
SELECT name, phone, blood_group FROM patients WHERE national_id = 'SL555555';

-- =====================================================================
-- CLEAN UP: remove the test patient (its appointment and record go with it).
-- =====================================================================
DELETE FROM patients WHERE national_id = 'SL555555';
