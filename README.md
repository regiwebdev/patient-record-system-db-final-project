# Patient Record System: PostgreSQL Database

DCOMP 114 Database Systems, Group Project (Limkokwing University, Sierra Leone).
This repository holds the **PostgreSQL backend** of the Patient Record System. The frontend
(Python, OOP and PyQt6) is the PROG211 OOP 1 project, which uses this database.

**Group members:** [Reginald Obededom Alex Michael Johnson - 905006260], [Sidi Mohamed Saccoh - 905005747], [Emmanuel Meemore Jones - 905006350], [Alhaji Dauda Kamara - 905006362], [Nathaniel Ernest Awoonor Renner - 905005845]
**OOP 1 repository:** _(https://github.com/regiwebdev/patient-record-system-oop-final-project.git)_

## What the database stores
| Table | Purpose |
|---|---|
| `patients` | Patient details: name, phone, date of birth, unique national ID, blood group |
| `doctors` | Doctor details: name, phone, date of birth, specialization, unique licence number |
| `appointments` | Links one patient and one doctor on a date, with a status (Scheduled, Completed, Cancelled) |
| `medical_records` | Diagnosis and treatment of a patient, with the date created |
| `audit_log` | History written automatically by triggers (status changes and deleted patients) |

The physical model is in `diagrams/erd.png`.

## Design
- **Relationships:** one patient has many appointments and many medical records; one doctor has many appointments.
- **Keys:** every table has a `SERIAL` primary key; appointments and records use foreign keys with `ON DELETE CASCADE`.
- **Constraints:** `NOT NULL` on required fields, `UNIQUE` national ID and licence number, `CHECK` on appointment status.
- **Third Normal Form (3NF):** each fact is stored once. Doctor and patient details live in their own tables and appointments only store their IDs. No column depends on anything except its own table's key.

## Files (run them in this order)
| File | What it does |
|---|---|
| `01_schema.sql` | Creates the four tables, keys and constraints |
| `02_sample_data.sql` | Empties the tables and loads realistic sample data (10 patients, 5 doctors, 14 appointments, 12 records). Safe to run again |
| `03_queries.sql` | 22 SQL queries: SELECT, WHERE, ORDER BY, JOIN, GROUP BY, HAVING, subqueries, INSERT, UPDATE, DELETE |
| `04_views.sql` | 4 views: appointment details, patient summary (masked national ID), doctor workload, upcoming appointments |
| `05_indexes.sql` | 7 indexes, including a partial index, and an `EXPLAIN` proof |
| `06_functions.sql` | 2 functions and 2 stored procedures (age, history, book and complete an appointment) |
| `07_triggers.sql` | Creates `audit_log` and 3 triggers (log deleted patients, guard appointment status, clean national IDs) |
| `08_transactions.sql` | 4 demos of BEGIN, COMMIT, ROLLBACK and SAVEPOINT |
| `TESTING.md` | Database testing results |
| `diagrams/erd.png` | Physical model |

## Setup instructions
1. Install PostgreSQL (pgAdmin 4 is included in the installer).
2. In pgAdmin, create an empty database named `patient_records`.
3. Open the Query Tool on `patient_records`, then run the files `01` to `07` one after another
   (open the file, press F5). Files `03` and `08` are demonstrations: select one query or one demo at a time.
4. Check the data: `SELECT * FROM patients;` should return 10 rows.
5. Run `02_sample_data.sql` again at any time to reset the sample data.

## Main features
- Complete CRUD for patients, doctors, appointments and medical records
- Data integrity through keys, unique rules, CHECK constraints and cascading deletes
- Views for common reports and for privacy (national IDs are masked)
- Indexes on foreign keys, names and dates
- Business rules inside the database: validated booking, no re-opening of finished appointments
- Automatic audit trail through triggers
- Transactions so that related changes are saved together or not at all

## How it supports the OOP 1 application
The PyQt6 application (`database/db.py` in the OOP repository) connects with `psycopg2`, using the same four tables.
Saving, updating or deleting in the window runs parameterised SQL on these tables, and the application loads the data
again when it starts. The database password is typed in the application's login window and is never stored in the code.
`audit_log`, the views, functions and triggers work in the background and do not change the application.
Do not rename tables or columns, or the application will stop working.

## Testing
See `TESTING.md` for the tests and their results.

## Notes
- Only dummy data is used.
- Licence: MIT (see the OOP repository).
