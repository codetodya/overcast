package match

import (
	"context"
	"encoding/json"
	"log"
	"time"

	"github.com/sumit/overcast/internal/leaderboard"
	"github.com/sumit/overcast/internal/scoring"
	"github.com/sumit/overcast/internal/ws"
	"github.com/sumit/overcast/pkg/db"
)

// OverResult stores the runs scored in a single over.
type OverResult struct {
	Over int `json:"over"`
	Runs int `json:"runs"`
}

// MatchState represents the current state from a data source.
type MatchState struct {
	MatchID      string       `json:"match_id"`
	Status       string       `json:"status"`
	CurrentOver  float64      `json:"current_over"`
	Score        string       `json:"score"`
	LastOverRuns int          `json:"last_over_runs"`
	OverHistory  []OverResult `json:"over_history"`
}

// MatchDataSource is the interface for match data providers.
type MatchDataSource interface {
	// FetchState returns the current state of a match.
	FetchState(ctx context.Context, matchID string) (*MatchState, error)
}

// StartIngestion begins polling for match updates.
func StartIngestion(ctx context.Context, source MatchDataSource, matchID string) {
	ticker := time.NewTicker(5 * time.Second)
	defer ticker.Stop()

	var lastOver float64

	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			state, err := source.FetchState(ctx, matchID)
			if err != nil {
				log.Printf("ingestion error for %s: %v", matchID, err)
				continue
			}

			updateMatchState(ctx, state)

			if state.CurrentOver > lastOver && state.Status == "live" {
				go scoreCompletedOver(ctx, matchID, int(lastOver)+1, state.LastOverRuns)
				lastOver = state.CurrentOver
			}

			broadcastState(matchID, state)

			if state.Status == "completed" {
				return
			}
		}
	}
}

func updateMatchState(ctx context.Context, state *MatchState) {
	_, err := db.Pool.Exec(ctx,
		`UPDATE matches SET status = $1, current_over = $2, current_score = $3, updated_at = NOW()
		 WHERE id = $4`,
		state.Status, state.CurrentOver, state.Score, state.MatchID,
	)
	if err != nil {
		log.Printf("failed to update match state: %v", err)
	}
}

func scoreCompletedOver(ctx context.Context, matchID string, overNumber, actualRuns int) {
	rows, err := db.Pool.Query(ctx,
		`SELECT id, user_id, group_id, predicted_value FROM predictions
		 WHERE match_id = $1 AND prediction_type = 'OVER' AND over_number = $2`,
		matchID, overNumber,
	)
	if err != nil {
		log.Printf("failed to query predictions for over %d: %v", overNumber, err)
		return
	}
	defer rows.Close()

	for rows.Next() {
		var predID, userID, groupID string
		var predictedValue int
		if err := rows.Scan(&predID, &userID, &groupID, &predictedValue); err != nil {
			log.Printf("failed to scan prediction: %v", err)
			continue
		}

		points := scoring.ScoreOver(predictedValue, actualRuns)
		updatePredictionResult(ctx, predID, points, actualRuns)

		if points > 0 {
			if err := leaderboard.UpdateScore(ctx, groupID, matchID, userID, float64(points)); err != nil {
				log.Printf("failed to update leaderboard: %v", err)
			}
		}
	}
}

func updatePredictionResult(ctx context.Context, predID string, points, actualValue int) {
	_, err := db.Pool.Exec(ctx,
		`UPDATE predictions SET points_awarded = $1, actual_value = $2 WHERE id = $3`,
		points, actualValue, predID,
	)
	if err != nil {
		log.Printf("failed to update prediction result: %v", err)
	}
}

func broadcastState(matchID string, state *MatchState) {
	hub := ws.GetOrCreateHub(matchID)
	data, err := json.Marshal(state)
	if err != nil {
		log.Printf("failed to marshal state: %v", err)
		return
	}
	hub.Broadcast(data)
}
