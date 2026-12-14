PRAGMA foreign_keys = ON;

CREATE TABLE badges (
    badge_id TEXT PRIMARY KEY
);
CREATE TABLE shifts (
    shift_id INTEGER PRIMARY KEY,
    badge_id TEXT NOT NULL REFERENCES badges(badge_id),
    starts_at TEXT NOT NULL,
    ends_at TEXT NOT NULL,
    CHECK (starts_at < ends_at)
);
CREATE TABLE access_events (
    event_id INTEGER PRIMARY KEY,
    badge_id TEXT NOT NULL REFERENCES badges(badge_id),
    door TEXT NOT NULL,
    occurred_at TEXT NOT NULL,
    decision TEXT NOT NULL CHECK (decision IN ('granted', 'denied'))
);
CREATE INDEX event_lookup ON access_events(badge_id, door, decision, occurred_at);

-- Fictional data. All timestamps use the same local clock and format.
INSERT INTO badges VALUES ('B-101'), ('B-202'), ('B-303'), ('B-404');
INSERT INTO shifts VALUES
    (1,'B-101','2026-12-14 08:00:00','2026-12-14 16:00:00'),
    (2,'B-202','2026-12-14 22:00:00','2026-12-15 06:00:00'),
    (3,'B-303','2026-12-14 08:00:00','2026-12-14 16:00:00');
INSERT INTO access_events VALUES
    (1,'B-101','Lobby','2026-12-14 08:00:00','granted'),
    (2,'B-101','Storage','2026-12-14 18:42:00','granted'),
    (3,'B-202','Lobby','2026-12-15 00:20:00','granted'),
    (4,'B-303','Storage','2026-12-14 09:11:00','denied'),
    (5,'B-303','Storage','2026-12-14 09:13:00','denied'),
    (6,'B-303','Storage','2026-12-14 09:14:00','denied'),
    (7,'B-303','Lobby','2026-12-14 09:15:00','denied'),
    (8,'B-404','Lobby','2026-12-14 12:00:00','granted'),
    (9,'B-101','Lobby','2026-12-14 15:59:59','granted');
