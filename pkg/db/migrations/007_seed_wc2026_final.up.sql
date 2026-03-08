INSERT INTO matches (id, team_a, team_b, venue, format, overs_per_side, start_time, status)
VALUES (
    'WC2026-FINAL-001',
    'India',
    'New Zealand',
    'Narendra Modi Stadium, Ahmedabad',
    'T20I',
    20,
    '2026-03-08T13:30:00+05:30',
    'scheduled'
)
ON CONFLICT (id) DO NOTHING;
