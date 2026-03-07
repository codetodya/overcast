CREATE TYPE match_status AS ENUM ('upcoming', 'live', 'completed', 'abandoned');
CREATE TYPE match_format AS ENUM ('T20I', 'ODI', 'Test');

CREATE TABLE matches (
    id VARCHAR(50) PRIMARY KEY,
    team_a VARCHAR(100) NOT NULL,
    team_b VARCHAR(100) NOT NULL,
    format match_format NOT NULL,
    start_time TIMESTAMPTZ NOT NULL,
    status match_status NOT NULL DEFAULT 'upcoming',
    current_over DECIMAL(5,1) DEFAULT 0,
    current_score JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_matches_status ON matches(status);
CREATE INDEX idx_matches_start_time ON matches(start_time);
