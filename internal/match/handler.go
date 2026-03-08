package match

import (
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/jackc/pgx/v5"
	"github.com/sumit/overcast/pkg/db"
)

// MatchResponse represents a match in API responses.
type MatchResponse struct {
	ID           string    `json:"id"`
	TeamA        string    `json:"team_a"`
	TeamB        string    `json:"team_b"`
	Venue        *string   `json:"venue"`
	Format       string    `json:"format"`
	OversPerSide int       `json:"overs_per_side"`
	StartTime    time.Time `json:"start_time"`
	Status       string    `json:"status"`
	CurrentOver  float64   `json:"current_over"`
	CurrentScore string    `json:"current_score"`
	CreatedAt    time.Time `json:"created_at"`
}

// ListMatchesHandler returns all matches, optionally filtered by status.
// GET /matches?status=scheduled
func ListMatchesHandler(c *gin.Context) {
	status := c.Query("status")

	var query string
	var args []interface{}

	if status != "" {
		query = `SELECT id, team_a, team_b, venue, format, overs_per_side,
		         start_time, status, current_over, current_score, created_at
		         FROM matches WHERE status = $1 ORDER BY start_time`
		args = append(args, status)
	} else {
		query = `SELECT id, team_a, team_b, venue, format, overs_per_side,
		         start_time, status, current_over, current_score, created_at
		         FROM matches ORDER BY start_time`
	}

	rows, err := db.Pool.Query(c.Request.Context(), query, args...)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	defer rows.Close()

	matches := []MatchResponse{}
	for rows.Next() {
		var m MatchResponse
		if err := rows.Scan(&m.ID, &m.TeamA, &m.TeamB, &m.Venue, &m.Format,
			&m.OversPerSide, &m.StartTime, &m.Status, &m.CurrentOver, &m.CurrentScore, &m.CreatedAt); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
			return
		}
		matches = append(matches, m)
	}

	c.JSON(http.StatusOK, gin.H{"matches": matches})
}

// GetMatchHandler returns a single match by ID.
// GET /matches/:matchId
func GetMatchHandler(c *gin.Context) {
	matchID := c.Param("matchId")

	var m MatchResponse
	err := db.Pool.QueryRow(c.Request.Context(),
		`SELECT id, team_a, team_b, venue, format, overs_per_side,
		 start_time, status, current_over, current_score, created_at
		 FROM matches WHERE id = $1`, matchID,
	).Scan(&m.ID, &m.TeamA, &m.TeamB, &m.Venue, &m.Format,
		&m.OversPerSide, &m.StartTime, &m.Status, &m.CurrentOver, &m.CurrentScore, &m.CreatedAt)
	if err == pgx.ErrNoRows {
		c.JSON(http.StatusNotFound, gin.H{"error": "match not found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"match": m})
}
