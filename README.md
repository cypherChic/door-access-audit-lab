# Door Access Audit Lab

A SQLite practice project for reviewing fictional badge and shift records. It flags granted access outside recorded shifts, distinguishes missing schedules, and identifies repeated denials at the same door. Alerts are leads, not findings of wrongdoing.

## Run it

Python 3 with its built-in SQLite module; no separate database install or packages required.

    python run_audit.py
    python -m unittest -v

Everything runs in memory. The SQL is in setup.sql and audit.sql. The review uses a LEFT JOIN on badge and shift interval, EXISTS to check schedule presence, and a self-join with GROUP BY and HAVING to count denials. See findings.md for the sample results and suggested next checks.

The sample includes a shift crossing midnight. Timestamps are assumed to use a common clock and fixed format. Three denials within five minutes are a review threshold chosen for this exercise. The query can return overlapping windows in other datasets; it does not automatically group them into separate incidents. This is not connected to any actual doors or employee systems.
