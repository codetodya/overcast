package waitlist

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/jackc/pgx/v5"
	"github.com/sumit/overcast/pkg/db"
)

type JoinRequest struct {
	Email      string `json:"email" binding:"required,email"`
	ReferredBy string `json:"referred_by,omitempty"`
}

type WaitlistEntry struct {
	ID           string    `json:"id"`
	Email        string    `json:"email"`
	ReferralCode string    `json:"referral_code"`
	Position     int       `json:"position"`
	SignedUpAt   time.Time `json:"signed_up_at"`
}

func generateReferralCode() (string, error) {
	b := make([]byte, 4)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return hex.EncodeToString(b), nil
}

// JoinHandler adds a user to the waitlist.
// POST /waitlist
func JoinHandler(c *gin.Context) {
	var req JoinRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "valid email is required"})
		return
	}

	// Check if already on waitlist
	var existing WaitlistEntry
	err := db.Pool.QueryRow(context.Background(),
		`SELECT id, email, referral_code, position, signed_up_at FROM waitlist WHERE email = $1`,
		req.Email,
	).Scan(&existing.ID, &existing.Email, &existing.ReferralCode, &existing.Position, &existing.SignedUpAt)
	if err == nil {
		c.JSON(http.StatusOK, gin.H{
			"message":  "already on waitlist",
			"waitlist": existing,
		})
		return
	}

	// Validate referral code exists if provided
	if req.ReferredBy != "" {
		var refID string
		err := db.Pool.QueryRow(context.Background(),
			`SELECT id FROM waitlist WHERE referral_code = $1`, req.ReferredBy,
		).Scan(&refID)
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid referral code"})
			return
		}
	}

	code, err := generateReferralCode()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to generate referral code"})
		return
	}

	// Use a transaction: get next position, insert, then apply referral bonus
	tx, err := db.Pool.Begin(context.Background())
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	defer tx.Rollback(context.Background())

	// Next position = current max + 1
	var nextPos int
	err = tx.QueryRow(context.Background(),
		`SELECT COALESCE(MAX(position), 0) + 1 FROM waitlist`,
	).Scan(&nextPos)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	var entry WaitlistEntry
	var referredBy *string
	if req.ReferredBy != "" {
		referredBy = &req.ReferredBy
	}

	err = tx.QueryRow(context.Background(),
		`INSERT INTO waitlist (email, referral_code, referred_by, position)
		 VALUES ($1, $2, $3, $4)
		 RETURNING id, email, referral_code, position, signed_up_at`,
		req.Email, code, referredBy, nextPos,
	).Scan(&entry.ID, &entry.Email, &entry.ReferralCode, &entry.Position, &entry.SignedUpAt)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to join waitlist"})
		return
	}

	// Referral bonus: move referrer up 5 positions
	if req.ReferredBy != "" {
		_, err = tx.Exec(context.Background(),
			`UPDATE waitlist SET position = GREATEST(position - 5, 1)
			 WHERE referral_code = $1`, req.ReferredBy,
		)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
			return
		}
	}

	if err := tx.Commit(context.Background()); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"waitlist": entry})
}

// PositionHandler returns the waitlist position for an email.
// GET /waitlist?email=...
func PositionHandler(c *gin.Context) {
	email := c.Query("email")
	if email == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "email query parameter required"})
		return
	}

	var entry WaitlistEntry
	err := db.Pool.QueryRow(context.Background(),
		`SELECT id, email, referral_code, position, signed_up_at FROM waitlist WHERE email = $1`,
		email,
	).Scan(&entry.ID, &entry.Email, &entry.ReferralCode, &entry.Position, &entry.SignedUpAt)
	if err == pgx.ErrNoRows {
		c.JSON(http.StatusNotFound, gin.H{"error": "email not found on waitlist"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	// Count total entries
	var total int
	db.Pool.QueryRow(context.Background(), `SELECT COUNT(*) FROM waitlist`).Scan(&total)

	c.JSON(http.StatusOK, gin.H{
		"waitlist": entry,
		"total":    total,
	})
}
