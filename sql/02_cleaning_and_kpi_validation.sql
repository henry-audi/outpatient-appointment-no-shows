SELECT COUNT(*) AS missing_reminders
FROM outpatient_scheduling.appointments_deduped
WHERE reminder_status IS NULL
   OR TRIM(reminder_status) = '';
   
SELECT COUNT(*) AS visit_types_with_extra_spaces
FROM outpatient_scheduling.appointments_deduped
WHERE CHAR_LENGTH(visit_type) > CHAR_LENGTH(TRIM(visit_type));

CREATE OR REPLACE VIEW outpatient_scheduling.appointments_clean AS
SELECT
    appointment_id,
    patient_id,
    clinic_id,
    CASE LOWER(TRIM(visit_type))
        WHEN 'new patient' THEN 'New Patient'
        WHEN 'follow-up' THEN 'Follow-up'
        WHEN 'routine checkup' THEN 'Routine Checkup'
        ELSE TRIM(visit_type)
    END AS visit_type,
    CAST(booking_date AS DATE) AS booking_date,
    CAST(scheduled_at AS DATETIME) AS scheduled_at,
    COALESCE(NULLIF(TRIM(reminder_status), ''), 'Unknown') AS reminder_status,
    appointment_status
FROM outpatient_scheduling.appointments_deduped;

SELECT
    COUNT(*) AS appointments,
    SUM(reminder_status = 'Unknown') AS unknown_reminders,
    COUNT(DISTINCT visit_type) AS visit_types
FROM outpatient_scheduling.appointments_clean;

SELECT
    SUM(appointment_status = 'No-show') AS no_shows,
    SUM(appointment_status IN ('Attended', 'No-show')) AS expected_visits,
    ROUND(100 * SUM(appointment_status = 'No-show')
          / NULLIF(SUM(appointment_status IN ('Attended', 'No-show')), 0), 1)
        AS no_show_pct,
    ROUND(100 * SUM(appointment_status = 'Cancelled') / COUNT(*), 1)
        AS cancellation_pct
FROM outpatient_scheduling.appointments_clean;