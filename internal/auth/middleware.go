package auth

import (
	"context"
	"log"
	"net/http"
	"strings"
	"sync"

	firebase "firebase.google.com/go/v4"
	firebaseAuth "firebase.google.com/go/v4/auth"
	"github.com/gin-gonic/gin"
)

var (
	authClient *firebaseAuth.Client
	once       sync.Once
)

func getAuthClient() *firebaseAuth.Client {
	once.Do(func() {
		app, err := firebase.NewApp(context.Background(), nil)
		if err != nil {
			log.Fatalf("failed to initialize firebase app: %v", err)
		}
		client, err := app.Auth(context.Background())
		if err != nil {
			log.Fatalf("failed to get firebase auth client: %v", err)
		}
		authClient = client
	})
	return authClient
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

		client := getAuthClient()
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
