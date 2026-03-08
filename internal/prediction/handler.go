package prediction

import (
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/jackc/pgx/v5"
	"github.com/sumit/overcast/internal/auth"
	"github.com/sumit/overcast/pkg/db"
)

// SubmitRequest is the payload for submitting a prediction.
type SubmitRequest struct {
	GroupID        string `json:"group_id" binding:"required"`
	MatchID        string `json:"match_id" binding:"required"`
	PredictionType string `json:"prediction_type" binding:"required"`
	OverNumber     *int   `json:"over_number"`
	PredictedValue int    `json:"predicted_value" binding:"required"`
}

// PredictionResponse represents a prediction in API responses.
type PredictionResponse struct {
	ID             string    `json:"id"`
	UserID         string    `json:"user_id"`
	GroupID        string    `json:"group_id"`
	MatchID        string    `json:"match_id"`
	PredictionType string    `json:"prediction_type"`
	OverNumber     *int      `json:"over_number"`
	PredictedValue int       `json:"predicted_value"`
	ActualValue    *int      `json:"actual_value"`
	PointsAwarded  int       `json:"points_awarded"`
	SubmittedAt    time.Time `json:"submitted_at"`
}

// SubmitPredictionHandler submits a new prediction.
// POST /predictions
func SubmitPredictionHandler(c *gin.Context) {
	firebaseUID, _ := c.Get("userID")
	userID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	var req SubmitRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid request: " + err.Error()})
		return
	}

	if err := validatePredictionType(req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if err := validateGroupMembership(c, userID, req.GroupID); err != nil {
		c.JSON(http.StatusForbidden, gin.H{"error": "not a member of this group"})
		return
	}

	if err := validatePredictionWindow(c, req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	var pred PredictionResponse
	err = db.Pool.QueryRow(c.Request.Context(),
		`INSERT INTO predictions (user_id, group_id, match_id, prediction_type, over_number, predicted_value)
		 VALUES ($1, $2, $3, $4, $5, $6)
		 RETURNING id, user_id, group_id, match_id, prediction_type, over_number, predicted_value, points_awarded, submitted_at`,
		userID, req.GroupID, req.MatchID, req.PredictionType, req.OverNumber, req.PredictedValue,
	).Scan(&pred.ID, &pred.UserID, &pred.GroupID, &pred.MatchID, &pred.PredictionType,
		&pred.OverNumber, &pred.PredictedValue, &pred.PointsAwarded, &pred.SubmittedAt)
	if err != nil {
		c.JSON(http.StatusConflict, gin.H{"error": "prediction already submitted for this combination"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"prediction": pred})
}

// GetMatchPredictionsHandler returns the current user's predictions for a match.
// GET /matches/:matchId/predictions
func GetMatchPredictionsHandler(c *gin.Context) {
	matchID := c.Param("matchId")
	firebaseUID, _ := c.Get("userID")
	userID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	rows, err := db.Pool.Query(c.Request.Context(),
		`SELECT id, user_id, group_id, match_id, prediction_type, over_number,
		        predicted_value, actual_value, points_awarded, submitted_at
		 FROM predictions
		 WHERE user_id = $1 AND match_id = $2
		 ORDER BY submitted_at`, userID, matchID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	defer rows.Close()

	predictions := []PredictionResponse{}
	for rows.Next() {
		var p PredictionResponse
		if err := rows.Scan(&p.ID, &p.UserID, &p.GroupID, &p.MatchID, &p.PredictionType,
			&p.OverNumber, &p.PredictedValue, &p.ActualValue, &p.PointsAwarded, &p.SubmittedAt); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
			return
		}
		predictions = append(predictions, p)
	}

	c.JSON(http.StatusOK, gin.H{"predictions": predictions})
}

func validatePredictionType(req SubmitRequest) error {
	switch req.PredictionType {
	case "TEAM_TOTAL":
		if req.OverNumber == nil {
			return &validationError{"over_number is required for TEAM_TOTAL (1 = first innings, 2 = second innings)"}
		}
		if *req.OverNumber != 1 && *req.OverNumber != 2 {
			return &validationError{"over_number must be 1 or 2 for TEAM_TOTAL predictions"}
		}
		return nil
	case "OVER":
		if req.OverNumber == nil {
			return &validationError{"over_number is required for OVER predictions"}
		}
		if req.PredictedValue < 0 || req.PredictedValue > 36 {
			return &validationError{"predicted_value must be 0-36 for OVER predictions"}
		}
		return nil
	default:
		return &validationError{"prediction_type must be TEAM_TOTAL or OVER"}
	}
}

func validateGroupMembership(c *gin.Context, userID, groupID string) error {
	var exists bool
	err := db.Pool.QueryRow(c.Request.Context(),
		`SELECT EXISTS(SELECT 1 FROM group_members WHERE group_id = $1 AND user_id = $2)`,
		groupID, userID,
	).Scan(&exists)
	if err != nil || !exists {
		return &validationError{"not a member"}
	}
	return nil
}

func validatePredictionWindow(c *gin.Context, req SubmitRequest) error {
	var status string
	var startTime time.Time
	var currentOver float64

	err := db.Pool.QueryRow(c.Request.Context(),
		`SELECT status, start_time, current_over FROM matches WHERE id = $1`,
		req.MatchID,
	).Scan(&status, &startTime, &currentOver)
	if err == pgx.ErrNoRows {
		return &validationError{"match not found"}
	}
	if err != nil {
		return &validationError{"internal error"}
	}

	now := time.Now()

	if req.PredictionType == "TEAM_TOTAL" {
		// Window: 24h before start → closes at toss (status must be scheduled)
		if status != "scheduled" {
			return &validationError{"team total predictions close at toss"}
		}
		windowOpen := startTime.Add(-24 * time.Hour)
		if now.Before(windowOpen) {
			return &validationError{"prediction window not open yet"}
		}
		return nil
	}

	// OVER prediction: match must be live
	if status != "live" && status != "innings_break" {
		return &validationError{"over predictions only available during live match"}
	}

	return nil
}

type validationError struct {
	msg string
}

func (e *validationError) Error() string {
	return e.msg
}
