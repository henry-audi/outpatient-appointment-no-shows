"""Regenerate the synthetic appointment CSV using Python's standard library."""

import argparse
import csv
import random
from datetime import date, timedelta
from itertools import product
from pathlib import Path


def generate(output):
    rng = random.Random(42)
    start = date(2026, 1, 1)
    calendar_days = [start + timedelta(days=i) for i in range(181)]
    weekdays = [day for day in calendar_days if day.weekday() < 5]
    slots = rng.sample(list(product(weekdays, "AB", range(16))), 900)
    visit_types = ["New Patient", "Follow-up", "Routine Checkup"]

    rows = []
    for number, (day, clinic, slot) in enumerate(sorted(slots), 1):
        visit_type = rng.choices(visit_types, [22, 53, 25])[0]
        mean_lead = 14 if visit_type == "New Patient" else 9
        lead_days = min(60, int(rng.expovariate(1 / mean_lead)))
        hour = 8 + slot // 2 + (slot >= 8)
        scheduled_at = f"{day} {hour:02d}:{slot % 2 * 30:02d}:00"
        reminder = "Sent" if lead_days > 0 and rng.random() < 0.85 else "Not Sent"

        if rng.random() < 0.09:
            status = "Cancelled"
        else:
            no_show_probability = 0.08 + 0.004 * lead_days + 0.03 * (hour < 10)
            status = "No-show" if rng.random() < no_show_probability else "Attended"

        rows.append([
            f"APT-{number:04d}", f"PAT-{rng.randint(1, 570):04d}", clinic,
            visit_type, day - timedelta(days=lead_days), scheduled_at,
            reminder, status,
        ])

    issue_rows = rng.sample(range(900), 15)
    for index in issue_rows[:6]:
        rows[index][6] = ""
    for index in issue_rows[6:10]:
        rows[index][3] = f" {rows[index][3].lower()} "
    rows.extend(rows[index].copy() for index in issue_rows[10:])
    rng.shuffle(rows)

    with output.open("x", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow([
            "appointment_id", "patient_id", "clinic_id", "visit_type",
            "booking_date", "scheduled_at", "reminder_status", "appointment_status",
        ])
        writer.writerows(rows)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Path to a new CSV file")
    generate(parser.parse_args().output)
