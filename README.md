# Outpatient Appointment No-Shows

An outpatient scheduling analysis that identifies where a clinic manager could pilot appointment reminders. The project covers 900 synthetic appointments at two fictional clinics from January through June 2026.

[Explore the interactive Tableau dashboard](https://public.tableau.com/views/OutpatientAppointmentNo-Shows/OutpatientAppointmentNo-Shows)

![Dashboard showing the overall KPIs, monthly clinic trends, a weekday heatmap, and no-show rates by booking lead time](tableau/dashboard_preview.png)

## Results

| Metric | Result | Definition |
|---|---:|---|
| Scheduled appointments | 900 | Unique appointment IDs across all outcomes |
| No-show rate | 13.8% | 112 no-shows ÷ 809 attended or missed appointments |
| Cancellation rate | 10.1% | 91 cancellations ÷ 900 scheduled appointments |
| Median booking lead time | 7 days | Median calendar days from booking to the scheduled date across all 900 appointments |

- **Clinic B in February** had the highest clinic-month rate and count, with 19 no-shows out of 74 expected visits (25.7%).
- **Tuesday late morning** had the highest weekday/time-block rate, with 12 no-shows out of 46 expected visits (26.1%). Two Thursday blocks also recorded 12 no-shows. Compare rates and volumes when picking a pilot group.
- **Bookings made 15+ days ahead** had the highest no-show rate within all three visit types. New-patient appointments in that band recorded 20 no-shows out of 77 expected visits (26.0%). This group combines an elevated rate with enough visits to consider as a pilot candidate.

The dataset is fully synthetic. The generator increases no-show probability with lead time and adds an early-morning effect. These patterns illustrate the workflow. Their applicability to real clinics and the effect of reminders would need to be tested on real data.

## Reproduce the analysis

1. **Data.** Use the [raw CSV](data/raw/synthetic_appointments_raw.csv). The [data dictionary](docs/data_dictionary.md) documents each field and the data-quality rules. To regenerate the input in a separate folder, run `python python/generate_appointments.py /tmp/synthetic_appointments_raw.csv` from the repository root.
2. **Excel.** Open the [review workbook](excel/appointment_review.xlsx). The PivotTable reconciles 697 attended visits, 91 cancellations, and 112 no-shows. The no-show numerator and denominator match the MySQL and Python checks.
3. **MySQL 8+.** In Workbench, open [script 01](sql/01_raw_validation_and_deduplication.sql). Run the database and raw-table setup statements first. Import the raw CSV once into the empty `outpatient_scheduling.appointments_raw` table with the Table Data Import Wizard. Then run the validation and deduplication statements in script 01. Expect 905 raw rows and 900 distinct bookings. Run [script 02](sql/02_cleaning_and_kpi_validation.sql) to standardize labels, parse dates, and reconcile rates. Run [script 03](sql/03_appointment_analysis.sql) for monthly trends, weekday/time blocks, lead-time groups, and the median.
4. **Python.** With pandas installed, open [the notebook](python/appointment_analysis.ipynb) from the `python/` folder in Jupyter and run the cells from top to bottom. It removes 5 exact duplicate rows, fills 6 missing reminder statuses, standardizes visit labels, validates lead times, and exports the [clean CSV](data/cleaned/synthetic_appointments_clean.csv).
5. **Tableau.** Open the public dashboard above. Set both filters to **All** to compare against the KPI table. Select Clinic A to check that the appointment count drops to 449. Hover over Tuesday late morning to see the rate and the underlying counts.
