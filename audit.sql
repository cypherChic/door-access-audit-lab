-- A matching shift includes its start but excludes its end.
CREATE VIEW granted_review AS
SELECT e.event_id, e.badge_id, e.door, e.occurred_at,
       CASE WHEN EXISTS (
           SELECT 1 FROM shifts AS s WHERE s.badge_id = e.badge_id
       ) THEN 'outside_recorded_shift' ELSE 'no_schedule_on_file' END AS reason
FROM access_events AS e
LEFT JOIN shifts AS active
    ON active.badge_id = e.badge_id
   AND e.occurred_at >= active.starts_at
   AND e.occurred_at < active.ends_at
WHERE e.decision = 'granted' AND active.shift_id IS NULL;

-- Count denials for the same badge and door, inside a five-minute window.
-- Each qualifying anchor produces a lead; nearby windows may overlap.
CREATE VIEW repeated_denials AS
SELECT a.event_id, a.badge_id, a.door, a.occurred_at AS window_start,
       MAX(e.occurred_at) AS last_denial, COUNT(*) AS denial_count
FROM access_events AS a
JOIN access_events AS e
  ON e.badge_id = a.badge_id AND e.door = a.door AND e.decision = 'denied'
 AND e.occurred_at BETWEEN a.occurred_at AND datetime(a.occurred_at, '+5 minutes')
WHERE a.decision = 'denied'
GROUP BY a.event_id, a.badge_id, a.door, a.occurred_at
HAVING COUNT(*) >= 3;
