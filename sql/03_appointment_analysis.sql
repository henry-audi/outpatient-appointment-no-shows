SELECT
    clinic_id,
    DATE_FORMAT(scheduled_at, '%Y-%m') AS scheduled_month,
    COUNT(*) AS scheduled_appointments,
    SUM(appointment_status = 'No-show') AS no_shows,
    SUM(appointment_status IN ('Attended', 'No-show')) AS expected_visits,
    ROUND(
        100 * SUM(appointment_status = 'No-show')
        / NULLIF(SUM(appointment_status IN ('Attended', 'No-show')), 0),
        1
    ) AS no_show_pct
FROM outpatient_scheduling.appointments_clean
GROUP BY clinic_id, scheduled_month
ORDER BY scheduled_month, clinic_id;

SELECT
    DAYNAME(scheduled_at) AS weekday,
    CASE
        WHEN HOUR(scheduled_at) < 10 THEN 'Early morning'
        WHEN HOUR(scheduled_at) < 12 THEN 'Late morning'
        ELSE 'Afternoon'
    END AS time_block,
    SUM(appointment_status = 'No-show') AS no_shows,
    COUNT(*) AS expected_visits,
    ROUND(100 * AVG(appointment_status = 'No-show'), 1) AS no_show_pct
FROM outpatient_scheduling.appointments_clean
WHERE appointment_status IN ('Attended', 'No-show')
GROUP BY weekday, time_block
ORDER BY no_shows DESC, no_show_pct DESC;

WITH eligible_appointments AS (
    SELECT
        visit_type,
        appointment_status,
        DATEDIFF(scheduled_at, booking_date) AS lead_days
    FROM outpatient_scheduling.appointments_clean
    WHERE appointment_status IN ('Attended', 'No-show')
)
SELECT
    visit_type,
    CASE
        WHEN lead_days <= 7 THEN '0–7 days'
        WHEN lead_days <= 14 THEN '8–14 days'
        ELSE '15+ days'
    END AS lead_time_group,
    COUNT(*) AS expected_visits,
    SUM(appointment_status = 'No-show') AS no_shows,
    ROUND(100 * AVG(appointment_status = 'No-show'), 1) AS no_show_pct
FROM eligible_appointments
WHERE lead_days >= 0
GROUP BY visit_type, lead_time_group
ORDER BY visit_type, MIN(lead_days);

WITH lead_times AS (
    SELECT DATEDIFF(scheduled_at, booking_date) AS lead_days
    FROM outpatient_scheduling.appointments_clean
),
ranked AS (
    SELECT
        lead_days,
        ROW_NUMBER() OVER (ORDER BY lead_days) AS row_num,
        COUNT(*) OVER () AS valid_count
    FROM lead_times
    WHERE lead_days >= 0
)
SELECT
    MAX(valid_count) AS appointments_checked,
    AVG(lead_days) AS median_lead_days
FROM ranked
WHERE row_num IN (FLOOR((valid_count + 1) / 2),
                  FLOOR((valid_count + 2) / 2));