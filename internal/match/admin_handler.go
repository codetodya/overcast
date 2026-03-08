package match

import (
	"encoding/json"
	"net/http"

	"github.com/gin-gonic/gin"
)

type teamScore struct {
	Runs    int `json:"runs"`
	Wickets int `json:"wickets"`
}

var validStatuses = map[string]bool{
	"scheduled":     true,
	"toss":          true,
	"live":          true,
	"innings_break": true,
	"completed":     true,
}

type updateStateRequest struct {
	Status       string  `json:"status"`
	CurrentOver  float64 `json:"current_over"`
	Score        string  `json:"score"`
	LastOverRuns int     `json:"last_over_runs"`
}

type advanceOverRequest struct {
	RunsScored int    `json:"runs_scored"`
	BattingTeam string `json:"batting_team"`
	Wickets     int    `json:"wickets"`
}

// UpdateMatchStateHandler replaces the MockSource state for a match.
// PUT /api/admin/matches/:matchId/state
func UpdateMatchStateHandler(source *MockSource) gin.HandlerFunc {
	return func(c *gin.Context) {
		matchID := c.Param("matchId")

		var req updateStateRequest
		if err := c.ShouldBindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid request body"})
			return
		}

		if !validStatuses[req.Status] {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid status"})
			return
		}
		if req.CurrentOver < 0 || req.CurrentOver > 40 {
			c.JSON(http.StatusBadRequest, gin.H{"error": "current_over must be 0-40"})
			return
		}
		if req.LastOverRuns < 0 || req.LastOverRuns > 36 {
			c.JSON(http.StatusBadRequest, gin.H{"error": "last_over_runs must be 0-36"})
			return
		}

		source.mu.Lock()
		_, exists := source.States[matchID]
		if !exists {
			source.mu.Unlock()
			c.JSON(http.StatusNotFound, gin.H{"error": "match not found"})
			return
		}
		source.States[matchID] = &MatchState{
			MatchID:      matchID,
			Status:       req.Status,
			CurrentOver:  req.CurrentOver,
			Score:        req.Score,
			LastOverRuns: req.LastOverRuns,
		}
		source.mu.Unlock()

		c.JSON(http.StatusOK, gin.H{"message": "state updated"})
	}
}

// AdvanceOverHandler increments the current over by 1, sets last_over_runs,
// and accumulates runs/wickets into the score JSON for the batting team.
// POST /api/admin/matches/:matchId/advance-over
func AdvanceOverHandler(source *MockSource) gin.HandlerFunc {
	return func(c *gin.Context) {
		matchID := c.Param("matchId")

		var req advanceOverRequest
		if err := c.ShouldBindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid request body"})
			return
		}

		if req.RunsScored < 0 || req.RunsScored > 36 {
			c.JSON(http.StatusBadRequest, gin.H{"error": "runs_scored must be 0-36"})
			return
		}
		if req.Wickets < 0 || req.Wickets > 10 {
			c.JSON(http.StatusBadRequest, gin.H{"error": "wickets must be 0-10"})
			return
		}

		source.mu.Lock()
		state, exists := source.States[matchID]
		if !exists {
			source.mu.Unlock()
			c.JSON(http.StatusNotFound, gin.H{"error": "match not found"})
			return
		}
		state.CurrentOver++
		state.LastOverRuns = req.RunsScored
		state.OverHistory = append(state.OverHistory, OverResult{
			Over: int(state.CurrentOver),
			Runs: req.RunsScored,
		})

		if req.BattingTeam != "" {
			state.Score = accumulateScore(
				state.Score, req.BattingTeam, req.RunsScored, req.Wickets,
			)
		}
		source.mu.Unlock()

		c.JSON(http.StatusOK, gin.H{
			"message":      "over advanced",
			"current_over": state.CurrentOver,
		})
	}
}

// accumulateScore parses the score JSON, adds runs and wickets
// for the given team, and returns the updated JSON string.
func accumulateScore(scoreJSON, team string, runs, wickets int) string {
	scores := map[string]teamScore{}
	if scoreJSON != "" && scoreJSON != "{}" {
		if err := json.Unmarshal([]byte(scoreJSON), &scores); err != nil {
			scores = map[string]teamScore{}
		}
	}
	ts := scores[team]
	ts.Runs += runs
	ts.Wickets += wickets
	scores[team] = ts
	data, err := json.Marshal(scores)
	if err != nil {
		return scoreJSON
	}
	return string(data)
}
