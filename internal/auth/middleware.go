package auth

import (
	"context"
	"fmt"
	"net/http"
	"strings"
	"sync"

	firebase "firebase.google.com/go/v4"
	firebaseAuth "firebase.google.com/go/v4/auth"
	"github.com/gin-gonic/gin"
)

var (
	authClient *firebaseAuth.Client
	authErr    error
	once       sync.Once
)

func getAuthClient() (*firebaseAuth.Client, error) {
	once.Do(func() {
		app, err := firebase.NewApp(context.Background(), nil)
		if err != nil {
			authErr = fmt.Errorf("failed to initialize firebase app: %w", err)
			return
		}
		client, err := app.Auth(context.Background())
		if err != nil {
			authErr = fmt.Errorf("failed to get firebase auth client: %w", err)
			return
		}
		authClient = client
	})
	return authClient, authErr
}

// ResetAuthClient resets the singleton for testing.
func ResetAuthClient() {
	once = sync.Once{}
	authClient = nil
	authErr = nil
}

func FirebaseAuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Allow WebSocket upgrade requests to pass token via query param
		token := c.Query("token")
		if token == "" {
			authHeader := c.GetHeader("Authorization")
			if authHeader == "" {
				c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "missing authorization header"})
				return
			}
			parts := strings.SplitN(authHeader, " ", 2)
			if len(parts) != 2 || strings.ToLower(parts[0]) != "bearer" {
				c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "invalid authorization format"})
				return
			}
			token = parts[1]
		}

		client, clientErr := getAuthClient()
		if clientErr != nil {
			c.AbortWithStatusJSON(http.StatusInternalServerError, gin.H{"error": "auth service unavailable"})
			return
		}
		decoded, err := client.VerifyIDToken(context.Background(), token)
		if err != nil {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "invalid or expired token"})
			return
		}

		c.Set("userID", decoded.UID)
		c.Set("firebaseToken", decoded)
		c.Next()
	}
}
