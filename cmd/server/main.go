package main

import (
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/sumit/overcast/internal/auth"
	"github.com/sumit/overcast/internal/ws"
)

func main() {
	r := gin.Default()

	// Auth middleware for protected routes
	authMiddleware := auth.FirebaseAuthMiddleware()

	// Public routes
	r.POST("/api/auth/register", placeholderHandler("register"))
	r.POST("/api/auth/login", placeholderHandler("login"))
	r.POST("/api/waitlist", placeholderHandler("joinWaitlist"))

	// Protected routes
	protected := r.Group("/api")
	protected.Use(authMiddleware)
	{
		// User
		protected.GET("/users/me", placeholderHandler("getProfile"))
		protected.PUT("/users/me", placeholderHandler("updateProfile"))

		// Matches
		protected.GET("/matches", placeholderHandler("listMatches"))
		protected.GET("/matches/:matchId", placeholderHandler("getMatch"))

		// Predictions
		protected.POST("/matches/:matchId/predictions", placeholderHandler("submitPrediction"))
		protected.GET("/matches/:matchId/predictions", placeholderHandler("getMyPredictions"))

		// Groups
		protected.POST("/groups", placeholderHandler("createGroup"))
		protected.GET("/groups", placeholderHandler("listGroups"))
		protected.GET("/groups/:groupId", placeholderHandler("getGroup"))
		protected.POST("/groups/:groupId/join", placeholderHandler("joinGroup"))
		protected.DELETE("/groups/:groupId/leave", placeholderHandler("leaveGroup"))
		protected.GET("/groups/:groupId/members", placeholderHandler("getGroupMembers"))

		// Leaderboard
		protected.GET("/leaderboard/global", placeholderHandler("globalLeaderboard"))
		protected.GET("/groups/:groupId/leaderboard", placeholderHandler("groupLeaderboard"))

		// WebSocket
		protected.GET("/ws/matches/:matchId", ws.HandleWebSocket)
	}

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	log.Printf("Starting OverCast server on :%s", port)
	if err := r.Run(":" + port); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}

func placeholderHandler(name string) gin.HandlerFunc {
	return func(c *gin.Context) {
		c.JSON(200, gin.H{"endpoint": name, "status": "not_implemented"})
	}
}
