"""Run the fictional SQLite audit in memory; no packages needed."""
import sqlite3
from pathlib import Path

HERE = Path(__file__).resolve().parent


def open_lab():
    db = sqlite3.connect(":memory:")
    for filename in ("setup.sql", "audit.sql"):
        db.executescript((HERE / filename).read_text(encoding="utf-8-sig"))
    return db


def main():
    db = open_lab()
    try:
        for title, query in (
            ("Granted access to review", "SELECT * FROM granted_review ORDER BY occurred_at"),
            ("Repeated denials", "SELECT * FROM repeated_denials ORDER BY window_start"),
        ):
            print(f"\n{title}")
            result = db.execute(query)
            print(" | ".join(col[0] for col in result.description))
            for row in result:
                print(" | ".join(map(str, row)))
    finally:
        db.close()


if __name__ == "__main__":
    main()
