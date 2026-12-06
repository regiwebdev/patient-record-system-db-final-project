# Database testing results

Project: Patient Record System, PostgreSQL backend (DCOMP 114 Database Systems).
Every test below uses the sample data from `02_sample_data.sql` (10 patients, 5 doctors,
14 appointments, 12 medical records). Reset the data before testing by running that file.

**Result:** each test was run with the project scripts, in the order of the files, in pgAdmin 4 (PostgreSQL 18)
and from the command line (PostgreSQL 16). **Pass** means the result matched the expected result.

## 1. Tables, keys and constraints

| # | Test | Expected result | Result |
|---|---|---|---|
| 1 | Run `01_schema.sql` | 4 tables created, no error | Pass |
| 2 | Run `02_sample_data.sql` | Counts 10 / 5 / 14 / 12 | Pass |
| 3 | Insert a patient with an existing national ID | Error: duplicate key `patients_national_id_key` | Pass |
| 4 | Insert an appointment with status `Waiting` | Error: CHECK constraint on status | Pass |
| 5 | Insert an appointment for patient 999 | Error: foreign key violation | Pass |
| 6 | Delete a patient who has appointments | The appointments are deleted too (ON DELETE CASCADE) | Pass |

## 2. SQL queries (`03_queries.sql`)

| # | Test | Expected result | Result |
|---|---|---|---|
| 7 | Q1 `SELECT * FROM patients` | 10 rows | Pass |
| 8 | Q3 blood group `O+` | Only patients with `O+` | Pass |
| 9 | Q7 appointments joined with patient and doctor names | 14 rows with names, not ID numbers | Pass |
| 10 | Q9 appointments per doctor | 5 rows, total 14 | Pass |
| 11 | Q17 to Q21 insert, update and delete a test patient | Each statement succeeds | Pass |
| 12 | Q22 appointments left after the delete | 14 (the test appointment was removed by CASCADE) | Pass |

## 3. Views (`04_views.sql`)

| # | Test | Expected result | Result |
|---|---|---|---|
| 13 | `SELECT * FROM v_appointment_details` | 14 rows | Pass |
| 14 | `SELECT * FROM v_patient_summary` | 10 rows, national ID masked as `****56` | Pass |
| 15 | `SELECT * FROM v_doctor_workload` | 5 rows, total_appointments adds up to 14 | Pass |
| 16 | `SELECT * FROM v_upcoming_appointments` | 8 rows on fresh sample data (7 once appointment 1 is completed), all Scheduled | Pass |

## 4. Indexes (`05_indexes.sql`)

| # | Test | Expected result | Result |
|---|---|---|---|
| 17 | List indexes from `pg_indexes` | 13 indexes (14 once `audit_log` exists), 7 of them start with `idx_` | Pass |
| 18 | `EXPLAIN` a search by patient name (sequential scan switched off) | Plan says `Index Scan using idx_patients_name` | Pass |

## 5. Functions and procedures (`06_functions.sql`)

| # | Test | Expected result | Result |
|---|---|---|---|
| 19 | `SELECT fn_patient_age(1)` | A whole number (25 on 2 December 2026) | Pass |
| 20 | `SELECT * FROM fn_patient_history(1)` | 2 records, newest first | Pass |
| 21 | `CALL sp_book_appointment(1, 2, '2026-12-30')` | Notice "Appointment booked", one new appointment | Pass |
| 22 | `CALL sp_book_appointment(999, 2, '2026-12-30')` | Error: Patient 999 does not exist | Pass |
| 23 | `CALL sp_book_appointment(1, 2, '2020-01-01')` | Error: Cannot book an appointment in the past | Pass |
| 24 | `CALL sp_complete_appointment(1)` | Appointment 1 becomes Completed | Pass |

## 6. Triggers (`07_triggers.sql`)

| # | Test | Expected result | Result |
|---|---|---|---|
| 25 | Insert a patient with national ID ` sl 777 ` | Saved as `SL777` | Pass |
| 26 | Change an appointment from Scheduled to Completed | One row added to `audit_log` | Pass |
| 27 | Change a Completed appointment back to Scheduled | Error: it cannot be scheduled again | Pass |
| 28 | Delete a patient | One row added to `audit_log` ("Deleted patient ...") | Pass |

## 7. Transactions (`08_transactions.sql`)

| # | Test | Expected result | Result |
|---|---|---|---|
| 29 | Demo 1: three inserts, then COMMIT | The patient, appointment and record are all saved | Pass |
| 30 | Demo 2: delete all medical records, then ROLLBACK | 0 inside the transaction, all records back afterwards | Pass |
| 31 | Demo 3: second insert breaks the unique rule, then ROLLBACK | Error, and the first (valid) insert is cancelled too | Pass |
| 32 | Demo 4: SAVEPOINT then ROLLBACK TO | Only the last change is cancelled, the earlier one is saved | Pass |

## 8. Application integration (OOP project)

| # | Test | Expected result | Result |
|---|---|---|---|
| 33 | Connect from the PyQt6 login window | The main window opens | Checked in the application |
| 34 | Add, update and delete a patient in the application | The change is visible in pgAdmin (`SELECT * FROM patients`) | Checked in the application |

Notes
- Tests 33 and 34 were checked with the running application (screenshots in the OOP report).
- Tests that are meant to fail (3, 4, 5, 22, 23, 27, 31) pass when the expected error appears.
