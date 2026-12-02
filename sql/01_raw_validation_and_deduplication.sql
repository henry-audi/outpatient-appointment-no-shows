CREATE DATABASE IF NOT EXISTS outpatient_scheduling;
USE outpatient_scheduling;
SELECT DATABASE() AS active_database;

CREATE TABLE IF NOT EXISTS outpatient_scheduling.appointments_raw (
    appointment_id     VARCHAR(20),
    patient_id         VARCHAR(20),
    clinic_id          VARCHAR(10),
    visit_type         VARCHAR(50),
    booking_date       VARCHAR(20),
    scheduled_at       VARCHAR(30),
    reminder_status    VARCHAR(20),
    appointment_status VARCHAR(20)
);

SHOW TABLES FROM outpatient_scheduling;

SELECT 
	COUNT(*) AS raw_rows,
    COUNT(DISTINCT appointment_id) AS unique_appointment_ids
FROM appointments_raw;

SELECT appointment_id, COUNT(*) AS copies
FROM outpatient_scheduling.appointments_raw
GROUP BY appointment_id, patient_id, clinic_id, visit_type,
         booking_date, scheduled_at, reminder_status, appointment_status
HAVING COUNT(*) > 1
ORDER BY appointment_id;

CREATE OR REPLACE VIEW outpatient_scheduling.appointments_deduped AS
SELECT DISTINCT *
FROM outpatient_scheduling.appointments_raw;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT appointment_id) AS unique_appointments
FROM outpatient_scheduling.appointments_deduped;