-- Drop old prediction_type enum and recreate with correct values
-- Also add group_id FK to predictions

ALTER TABLE predictions DROP CONSTRAINT IF EXISTS predictions_prediction_type_check;

-- Drop old type and create new one
DROP TYPE IF EXISTS prediction_type CASCADE;
CREATE TYPE prediction_type AS ENUM ('TEAM_TOTAL', 'OVER');

-- Recreate predictions table with correct schema
DROP TABLE IF EXISTS predictions;
CREATE TABLE predictions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    group_id UUID NOT NULL REFERENCES groups(id),
    match_id VARCHAR(50) NOT NULL REFERENCES matches(id),
    prediction_type prediction_type NOT NULL,
    over_number INTEGER,
    predicted_value INTEGER NOT NULL,
    points_awarded INTEGER DEFAULT 0,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Unique constraint for OVER predictions (over_number is NOT NULL)
CREATE UNIQUE INDEX IF NOT EXISTS idx_predictions_unique_over
    ON predictions(user_id, group_id, match_id, prediction_type, over_number)
    WHERE over_number IS NOT NULL;

-- Unique constraint for TEAM_TOTAL predictions (over_number IS NULL)
CREATE UNIQUE INDEX IF NOT EXISTS idx_predictions_unique_team_total
    ON predictions(user_id, group_id, match_id, prediction_type)
    WHERE over_number IS NULL;

CREATE INDEX IF NOT EXISTS idx_predictions_user_match ON predictions(user_id, match_id);
CREATE INDEX IF NOT EXISTS idx_predictions_match_over ON predictions(match_id, over_number);
CREATE INDEX IF NOT EXISTS idx_predictions_group ON predictions(group_id, match_id);
