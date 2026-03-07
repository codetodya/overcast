package auth

import (
	"context"
	"net/http"
	"time"

	firebaseAuth "firebase.google.com/go/v4/auth"
	"github.com/gin-gonic/gin"
	"github.com/sumit/overcast/pkg/db"
)

type UserResponse struct {
	ID          string    `json:"id"`
	FirebaseUID string    `json:"firebase_uid"`
	Email       string    `json:"email"`
	DisplayName string    `json:"display_name"`
	AvatarURL   *string   `json:"avatar_url"`
	CreatedAt   time.Time `json:"created_at"`
}

// VerifyHandler validates a Firebase token and upserts the user.
// POST /auth/verify
// The Firebase auth middleware has already validated the token and set userID + firebaseToken.
func VerifyHandler(c *gin.Context) {
	uid, _ := c.Get("userID")
	firebaseUID := uid.(string)

	tokenVal, _ := c.Get("firebaseToken")
	token, ok := tokenVal.(*firebaseAuth.Token)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "invalid token in context"})
		return
	}
	claims := token.Claims

	email, _ := claims["email"].(string)
	name, _ := claims["name"].(string)
	picture, _ := claims["picture"].(string)

	if email == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "email not found in token"})
		return
	}
	if name == "" {
		name = email
	}

	var user UserResponse
	var avatarURL *string
	if picture != "" {
		avatarURL = &picture
	}

	err := db.Pool.QueryRow(context.Background(),
		`INSERT INTO users (firebase_uid, email, display_name, avatar_url)
		 VALUES ($1, $2, $3, $4)
		 ON CONFLICT (firebase_uid)
		 DO UPDATE SET email = EXCLUDED.email,
		               display_name = EXCLUDED.display_name,
		               avatar_url = EXCLUDED.avatar_url,
		               updated_at = NOW()
		 RETURNING id, firebase_uid, email, display_name, avatar_url, created_at`,
		firebaseUID, email, name, avatarURL,
	).Scan(&user.ID, &user.FirebaseUID, &user.Email, &user.DisplayName, &user.AvatarURL, &user.CreatedAt)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to upsert user"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"user": user})
}
