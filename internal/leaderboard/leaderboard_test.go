package leaderboard

import (
	"context"
	"os"
	"testing"

	"github.com/sumit/overcast/pkg/db"
)

func setupTestRedis(t *testing.T) {
	t.Helper()
	redisURL := os.Getenv("TEST_REDIS_URL")
	if redisURL == "" {
		redisURL = "localhost:6379"
	}
	os.Setenv("REDIS_URL", redisURL)
	if err := db.InitRedis(context.Background()); err != nil {
		t.Skip("Redis not available, skipping test")
	}

	t.Cleanup(func() {
		db.RedisClient.FlushDB(context.Background())
		db.CloseRedis()
	})
}

func TestUpdateAndGetLeaderboard(t *testing.T) {
	setupTestRedis(t)
	ctx := context.Background()

	groupID := "test-group-1"
	matchID := "test-match-1"

	// Add scores
	if err := UpdateScore(ctx, groupID, matchID, "user-a", 25); err != nil {
		t.Fatalf("failed to update score: %v", err)
	}
	if err := UpdateScore(ctx, groupID, matchID, "user-b", 15); err != nil {
		t.Fatalf("failed to update score: %v", err)
	}
	if err := UpdateScore(ctx, groupID, matchID, "user-a", 10); err != nil {
		t.Fatalf("failed to update score: %v", err)
	}

	entries, err := GetLeaderboard(ctx, groupID, matchID)
	if err != nil {
		t.Fatalf("failed to get leaderboard: %v", err)
	}

	if len(entries) != 2 {
		t.Fatalf("expected 2 entries, got %d", len(entries))
	}

	// user-a should be first with 35 points
	if entries[0].Member != "user-a" {
		t.Errorf("expected user-a first, got %v", entries[0].Member)
	}
	if entries[0].Score != 35 {
		t.Errorf("expected 35 points for user-a, got %v", entries[0].Score)
	}

	// user-b should be second with 15 points
	if entries[1].Member != "user-b" {
		t.Errorf("expected user-b second, got %v", entries[1].Member)
	}
	if entries[1].Score != 15 {
		t.Errorf("expected 15 points for user-b, got %v", entries[1].Score)
	}
}

func TestUpdateScore_Incremental(t *testing.T) {
	setupTestRedis(t)
	ctx := context.Background()

	groupID := "test-group-2"
	matchID := "test-match-2"

	for i := 0; i < 5; i++ {
		if err := UpdateScore(ctx, groupID, matchID, "user-x", 10); err != nil {
			t.Fatalf("failed to update score: %v", err)
		}
	}

	entries, err := GetLeaderboard(ctx, groupID, matchID)
	if err != nil {
		t.Fatalf("failed to get leaderboard: %v", err)
	}

	if len(entries) != 1 {
		t.Fatalf("expected 1 entry, got %d", len(entries))
	}
	if entries[0].Score != 50 {
		t.Errorf("expected 50 points, got %v", entries[0].Score)
	}
}
