package leaderboard

import (
	"context"
	"fmt"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/redis/go-redis/v9"
	"github.com/sumit/overcast/pkg/db"
)

// LeaderboardEntry represents a single entry in the leaderboard response.
type LeaderboardEntry struct {
	Rank        int     `json:"rank"`
	UserID      string  `json:"user_id"`
	DisplayName string  `json:"display_name"`
	AvatarURL   *string `json:"avatar_url"`
	TotalPoints float64 `json:"total_points"`
}

func redisKey(groupID, matchID string) string {
	return fmt.Sprintf("leaderboard:%s:%s", groupID, matchID)
}

// UpdateScore adds points to a user's score in the leaderboard for a group:match.
func UpdateScore(ctx context.Context, groupID, matchID, userID string, points float64) error {
	key := redisKey(groupID, matchID)
	return db.RedisClient.ZIncrBy(ctx, key, points, userID).Err()
}

// GetLeaderboard returns the sorted leaderboard for a group:match.
func GetLeaderboard(ctx context.Context, groupID, matchID string) ([]redis.Z, error) {
	key := redisKey(groupID, matchID)
	return db.RedisClient.ZRevRangeWithScores(ctx, key, 0, -1).Result()
}

// GetLeaderboardHandler returns the leaderboard for a group.
// GET /leaderboard/:groupId?match_id=...
func GetLeaderboardHandler(c *gin.Context) {
	groupID := c.Param("groupId")
	matchID := c.Query("match_id")
	if matchID == "" {
		matchID = "WC2026-FINAL-001"
	}

	entries, err := GetLeaderboard(c.Request.Context(), groupID, matchID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to get leaderboard"})
		return
	}

	result := make([]LeaderboardEntry, 0, len(entries))
	for i, entry := range entries {
		userID := entry.Member.(string)
		var displayName string
		var avatarURL *string

		err := db.Pool.QueryRow(c.Request.Context(),
			`SELECT display_name, avatar_url FROM users WHERE id = $1`, userID,
		).Scan(&displayName, &avatarURL)
		if err != nil {
			displayName = "Unknown"
		}

		result = append(result, LeaderboardEntry{
			Rank:        i + 1,
			UserID:      userID,
			DisplayName: displayName,
			AvatarURL:   avatarURL,
			TotalPoints: entry.Score,
		})
	}

	c.JSON(http.StatusOK, gin.H{"leaderboard": result})
}
