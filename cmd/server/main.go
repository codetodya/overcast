package main

import (
	"context"
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/sumit/overcast/pkg/env"

	"github.com/sumit/overcast/internal/auth"
	"github.com/sumit/overcast/internal/groups"
	"github.com/sumit/overcast/internal/leaderboard"
	"github.com/sumit/overcast/internal/match"
	"github.com/sumit/overcast/internal/prediction"
	"github.com/sumit/overcast/internal/waitlist"
	"github.com/sumit/overcast/internal/ws"
	"github.com/sumit/overcast/pkg/db"
)

func main() {
	env.LoadFile(".env")

	ctx := context.Background()

	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		dsn = "postgres://localhost:5432/overcast?sslmode=disable"
	}

	// Run migrations before connecting the pool
	if err := db.RunMigrations(dsn); err != nil {
		log.Fatalf("Failed to run migrations: %v", err)
	}

	if err := db.InitPostgres(ctx); err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	if err := db.InitRedis(ctx); err != nil {
		log.Printf("Warning: Redis not available: %v", err)
	} else {
		defer db.CloseRedis()
	}

	// Start match ingestion for seeded match
	source := match.NewMockSource()
	go match.StartIngestion(ctx, source, "WC2026-FINAL-001")

	r := gin.Default()

	authMiddleware := auth.FirebaseAuthMiddleware()

	// Health check (public, used by ALB)
	r.GET("/api/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok"})
	})

	// Public routes
	r.POST("/api/waitlist", waitlist.JoinHandler)
	r.GET("/api/waitlist", waitlist.PositionHandler)

	// Protected routes
	protected := r.Group("/api")
	protected.Use(authMiddleware)
	{
		// Auth
		protected.POST("/auth/verify", auth.VerifyHandler)

		// User profile
		protected.GET("/users/me", auth.GetProfileHandler)
		protected.PUT("/users/me", auth.UpdateProfileHandler)

		// Matches
		protected.GET("/matches", match.ListMatchesHandler)
		protected.GET("/matches/:matchId", match.GetMatchHandler)

		// Predictions
		protected.POST("/predictions", prediction.SubmitPredictionHandler)
		protected.GET("/matches/:matchId/predictions", prediction.GetMatchPredictionsHandler)

		// Groups
		protected.POST("/groups", groups.CreateGroupHandler)
		protected.GET("/groups", groups.ListGroupsHandler)
		protected.GET("/groups/:groupId", groups.GetGroupHandler)
		protected.POST("/groups/:groupId/join", groups.JoinGroupHandler)
		protected.DELETE("/groups/:groupId/leave", groups.LeaveGroupHandler)
		protected.GET("/groups/:groupId/members", groups.GetGroupMembersHandler)
		protected.DELETE("/groups/:groupId/members/:userId", groups.RemoveMemberHandler)

		// Leaderboard
		protected.GET("/leaderboard/:groupId", leaderboard.GetLeaderboardHandler)

		// WebSocket
		protected.GET("/ws/:matchId", ws.HandleWebSocket)
	}

	// Admin routes (API key auth, not Firebase)
	admin := r.Group("/api/admin")
	admin.Use(match.AdminAuthMiddleware())
	{
		admin.PUT("/matches/:matchId/state", match.UpdateMatchStateHandler(source))
		admin.POST("/matches/:matchId/advance-over", match.AdvanceOverHandler(source))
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
