package match

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"

	"github.com/gin-gonic/gin"
	"github.com/sumit/overcast/pkg/db"
)

func init() {
	gin.SetMode(gin.TestMode)
}

func setupTestDB(t *testing.T) {
	t.Helper()
	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		t.Skip("TEST_DATABASE_URL not set, skipping integration test")
	}
	os.Setenv("DATABASE_URL", dsn)
	if err := db.InitPostgres(context.Background()); err != nil {
		t.Fatalf("failed to init test db: %v", err)
	}

	_, err := db.Pool.Exec(context.Background(), `
		DO $$ BEGIN
			CREATE TYPE match_status AS ENUM ('scheduled', 'toss', 'live', 'innings_break', 'completed');
		EXCEPTION WHEN duplicate_object THEN NULL;
		END $$
	`)
	if err != nil {
		t.Fatalf("failed to create match_status type: %v", err)
	}

	_, err = db.Pool.Exec(context.Background(), `
		DO $$ BEGIN
			CREATE TYPE match_format AS ENUM ('T20I', 'ODI', 'Test');
		EXCEPTION WHEN duplicate_object THEN NULL;
		END $$
	`)
	if err != nil {
		t.Fatalf("failed to create match_format type: %v", err)
	}

	_, err = db.Pool.Exec(context.Background(), `
		CREATE TABLE IF NOT EXISTS matches (
			id VARCHAR(50) PRIMARY KEY,
			team_a VARCHAR(100) NOT NULL,
			team_b VARCHAR(100) NOT NULL,
			venue VARCHAR(200),
			format match_format NOT NULL,
			overs_per_side INTEGER NOT NULL DEFAULT 20,
			start_time TIMESTAMPTZ NOT NULL,
			status match_status NOT NULL DEFAULT 'scheduled',
			current_over DECIMAL(5,1) DEFAULT 0,
			current_score JSONB DEFAULT '{}',
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)
	`)
	if err != nil {
		t.Fatalf("failed to create matches table: %v", err)
	}

	// Seed test match
	_, err = db.Pool.Exec(context.Background(), `
		INSERT INTO matches (id, team_a, team_b, venue, format, overs_per_side, start_time, status)
		VALUES ('TEST-MATCH-001', 'India', 'Australia', 'MCG', 'T20I', 20, '2026-03-08T13:30:00+05:30', 'scheduled')
		ON CONFLICT (id) DO NOTHING
	`)
	if err != nil {
		t.Fatalf("failed to seed test match: %v", err)
	}

	t.Cleanup(func() {
		db.Pool.Exec(context.Background(), `DELETE FROM matches`)
		db.Close()
	})
}

func TestListMatches_All(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.GET("/matches", ListMatchesHandler)

	req := httptest.NewRequest(http.MethodGet, "/matches", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d; body: %s", w.Code, w.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	matches := resp["matches"].([]interface{})
	if len(matches) == 0 {
		t.Error("expected at least 1 match")
	}
}

func TestListMatches_FilterByStatus(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.GET("/matches", ListMatchesHandler)

	req := httptest.NewRequest(http.MethodGet, "/matches?status=scheduled", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d", w.Code)
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	matches := resp["matches"].([]interface{})
	for _, m := range matches {
		match := m.(map[string]interface{})
		if match["status"] != "scheduled" {
			t.Errorf("expected status 'scheduled', got %v", match["status"])
		}
	}
}

func TestGetMatch_Found(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.GET("/matches/:matchId", GetMatchHandler)

	req := httptest.NewRequest(http.MethodGet, "/matches/TEST-MATCH-001", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d; body: %s", w.Code, w.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	match := resp["match"].(map[string]interface{})
	if match["team_a"] != "India" {
		t.Errorf("expected team_a 'India', got %v", match["team_a"])
	}
}

func TestGetMatch_NotFound(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.GET("/matches/:matchId", GetMatchHandler)

	req := httptest.NewRequest(http.MethodGet, "/matches/NONEXISTENT", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusNotFound {
		t.Errorf("expected 404, got %d", w.Code)
	}
}
