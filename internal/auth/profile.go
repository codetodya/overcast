package auth

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/sumit/overcast/pkg/db"
)

// UpdateProfileRequest is the payload for updating user profile.
type UpdateProfileRequest struct {
	DisplayName *string `json:"display_name"`
	AvatarURL   *string `json:"avatar_url"`
	FCMToken    *string `json:"fcm_token"`
}

// GetProfileHandler returns the current user's profile.
// GET /users/me
func GetProfileHandler(c *gin.Context) {
	firebaseUID, _ := c.Get("userID")
	userID, err := GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "user not found"})
		return
	}

	var user UserResponse
	err = db.Pool.QueryRow(c.Request.Context(),
		`SELECT id, firebase_uid, email, display_name, avatar_url, created_at
		 FROM users WHERE id = $1`, userID,
	).Scan(&user.ID, &user.FirebaseUID, &user.Email, &user.DisplayName, &user.AvatarURL, &user.CreatedAt)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"user": user})
}

// UpdateProfileHandler updates the current user's profile.
// PUT /users/me
func UpdateProfileHandler(c *gin.Context) {
	firebaseUID, _ := c.Get("userID")
	userID, err := GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "user not found"})
		return
	}

	var req UpdateProfileRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid request"})
		return
	}

	if req.DisplayName != nil {
		_, err := db.Pool.Exec(c.Request.Context(),
			`UPDATE users SET display_name = $1, updated_at = NOW() WHERE id = $2`,
			*req.DisplayName, userID,
		)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to update display_name"})
			return
		}
	}

	if req.AvatarURL != nil {
		_, err := db.Pool.Exec(c.Request.Context(),
			`UPDATE users SET avatar_url = $1, updated_at = NOW() WHERE id = $2`,
			*req.AvatarURL, userID,
		)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to update avatar_url"})
			return
		}
	}

	if req.FCMToken != nil {
		_, err := db.Pool.Exec(c.Request.Context(),
			`UPDATE users SET fcm_token = $1, updated_at = NOW() WHERE id = $2`,
			*req.FCMToken, userID,
		)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to update fcm_token"})
			return
		}
	}

	// Return updated profile
	var user UserResponse
	err = db.Pool.QueryRow(c.Request.Context(),
		`SELECT id, firebase_uid, email, display_name, avatar_url, created_at
		 FROM users WHERE id = $1`, userID,
	).Scan(&user.ID, &user.FirebaseUID, &user.Email, &user.DisplayName, &user.AvatarURL, &user.CreatedAt)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"user": user})
}
