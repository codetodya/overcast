DO $$ BEGIN
    CREATE TYPE prediction_type AS ENUM ('over_runs', 'wicket', 'boundary', 'extras', 'match_winner');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS predictions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    match_id VARCHAR(50) NOT NULL REFERENCES matches(id),
    over_number INTEGER,
    prediction_type prediction_type NOT NULL,
    predicted_value JSONB NOT NULL,
    actual_value JSONB,
    points_awarded INTEGER DEFAULT 0,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_predictions_user_match ON predictions(user_id, match_id);
CREATE INDEX IF NOT EXISTS idx_predictions_match_over ON predictions(match_id, over_number);
