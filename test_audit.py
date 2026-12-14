import unittest

from run_audit import open_lab


class AuditTests(unittest.TestCase):
    def setUp(self):
        self.db = open_lab()
        self.addCleanup(self.db.close)

    def test_granted_review_separates_outside_shift_from_missing_schedule(self):
        rows = self.db.execute("SELECT event_id, reason FROM granted_review ORDER BY event_id")
        self.assertEqual(list(rows), [(2, "outside_recorded_shift"), (8, "no_schedule_on_file")])

    def test_overnight_shift_is_valid_after_midnight(self):
        result = self.db.execute("SELECT 1 FROM granted_review WHERE event_id = 3").fetchone()
        self.assertIsNone(result)

    def test_shift_end_is_excluded(self):
        self.db.execute(
            "INSERT INTO access_events VALUES (10,'B-101','Lobby','2026-12-14 16:00:00','granted')"
        )
        self.assertEqual(
            self.db.execute("SELECT reason FROM granted_review WHERE event_id=10").fetchone(),
            ("outside_recorded_shift",),
        )

    def test_repeat_denials_do_not_mix_different_doors(self):
        rows = self.db.execute("SELECT event_id, door, denial_count FROM repeated_denials")
        self.assertEqual(list(rows), [(4, "Storage", 3)])

    def test_outside_five_minute_window_is_excluded(self):
        self.db.execute("UPDATE access_events SET occurred_at='2026-12-14 09:16:01' WHERE event_id=6")
        self.assertIsNone(self.db.execute("SELECT 1 FROM repeated_denials WHERE event_id=4").fetchone())


if __name__ == "__main__":
    unittest.main()
