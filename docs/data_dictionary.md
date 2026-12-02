# Data dictionary

One row represents one synthetic appointment booking. The raw file has 905 rows, including five exact duplicates. The clean file has 900 rows, one per appointment ID.

| Field | Type | Definition |
|---|---|---|
| appointment_id | Text | Unique booking ID in the clean data |
| patient_id | Text | Fictional patient ID that can recur across bookings |
| clinic_id | Text | Fictional clinic, A or B |
| visit_type | Text | New Patient, Follow-up, or Routine Checkup. Four raw values have inconsistent spacing and case. |
| booking_date | Date | Date the appointment was booked, in YYYY-MM-DD format |
| scheduled_at | Date and time | Scheduled local start time, in YYYY-MM-DD HH:MM:SS format |
| reminder_status | Text | Sent or Not Sent. Six raw blanks become Unknown. |
| appointment_status | Text | Attended, No-show, or Cancelled |
| lead_days | Integer | Clean export only. Calendar days between booking and scheduled appointment. Same-day bookings have a value of zero. |

The generator uses seed 42 and samples weekday half-hour appointment slots without replacement within each clinic. Visit types are sampled with follow-ups most common. Booking lead times follow a capped exponential distribution with a longer average for new patients. Cancellation, reminder, and no-show statuses are simulated. The reminder assignment depends on lead time. The outcome simulation uses lead time and time of day, with no modeled reminder effect.
