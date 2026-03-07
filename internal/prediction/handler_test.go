package prediction

import (
	"bytes"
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

	// Create all required tables
	stmts := []string{
		`CREATE TABLE IF NOT EXISTS users (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			firebase_uid VARCHAR(128) UNIQUE NOT NULL,
			email VARCHAR(255) UNIQUE NOT NULL,
			display_name VARCHAR(100) NOT NULL,
			avatar_url TEXT,
			fcm_token TEXT,
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)`,
		`CREATE TABLE IF NOT EXISTS groups (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			name VARCHAR(100) NOT NULL,
			invite_code VARCHAR(20) UNIQUE NOT NULL,
			created_by UUID NOT NULL REFERENCES users(id),
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)`,
		`CREATE TABLE IF NOT EXISTS group_members (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
			user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
			role VARCHAR(20) NOT NULL DEFAULT 'member',
			joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			UNIQUE(group_id, user_id)
		)`,
		`DO $$ BEGIN
			CREATE TYPE match_status AS ENUM ('scheduled', 'toss', 'live', 'innings_break', 'completed');
		EXCEPTION WHEN duplicate_object THEN NULL;
		END $$`,
		`DO $$ BEGIN
			CREATE TYPE match_format AS ENUM ('T20I', 'ODI', 'Test');
		EXCEPTION WHEN duplicate_object THEN NULL;
		END $$`,
		`CREATE TABLE IF NOT EXISTS matches (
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
		)`,
		`DO $$ BEGIN
			CREATE TYPE prediction_type AS ENUM ('TEAM_TOTAL', 'OVER');
		EXCEPTION WHEN duplicate_object THEN NULL;
		END $$`,
		`CREATE TABLE IF NOT EXISTS predictions (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			user_id UUID NOT NULL REFERENCES users(id),
			group_id UUID NOT NULL REFERENCES groups(id),
			match_id VARCHAR(50) NOT NULL REFERENCES matches(id),
			prediction_type prediction_type NOT NULL,
			over_number INTEGER,
			predicted_value INTEGER NOT NULL,
			points_awarded INTEGER DEFAULT 0,
			submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)`,
		`CREATE UNIQUE INDEX IF NOT EXISTS idx_predictions_unique_over
			ON predictions(user_id, group_id, match_id, prediction_type, over_number)
			WHERE over_number IS NOT NULL`,
		`CREATE UNIQUE INDEX IF NOT EXISTS idx_predictions_unique_team_total
			ON predictions(user_id, group_id, match_id, prediction_type)
			WHERE over_number IS NULL`,
	}
	for _, stmt := range stmts {
		if _, err := db.Pool.Exec(context.Background(), stmt); err != nil {
			t.Fatalf("failed setup: %v (stmt: %s)", err, stmt[:50])
		}
	}

	t.Cleanup(func() {
		db.Pool.Exec(context.Background(), `DELETE FROM predictions`)
		db.Pool.Exec(context.Background(), `DELETE FROM group_members`)
		db.Pool.Exec(context.Background(), `DELETE FROM groups`)
		db.Pool.Exec(context.Background(), `DELETE FROM matches`)
		db.Pool.Exec(context.Background(), `DELETE FROM users`)
		db.Close()
	})
}

func createTestUser(t *testing.T, firebaseUID, email string) string {
	t.Helper()
	var userID string
	err := db.Pool.QueryRow(context.Background(),
		`INSERT INTO users (firebase_uid, email, display_name)
		 VALUES ($1, $2, 'Test User')
		 ON CONFLICT (firebase_uid) DO UPDATE SET email = EXCLUDED.email
		 RETURNING id`, firebaseUID, email,
	).Scan(&userID)
	if err != nil {
		t.Fatalf("failed to create test user: %v", err)
	}
	return userID
}

func createTestGroup(t *testing.T, userID string) string {
	t.Helper()
	var groupID string
	err := db.Pool.QueryRow(context.Background(),
		`INSERT INTO groups (name, invite_code, created_by)
		 VALUES ('Test Group', 'abc123', $1)
		 RETURNING id`, userID,
	).Scan(&groupID)
	if err != nil {
		t.Fatalf("failed to create test group: %v", err)
	}
	_, err = db.Pool.Exec(context.Background(),
		`INSERT INTO group_members (group_id, user_id, role) VALUES ($1, $2, 'host')`,
		groupID, userID,
	)
	if err != nil {
		t.Fatalf("failed to add host to group: %v", err)
	}
	return groupID
}

func createTestMatch(t *testing.T, matchID, status string) {
	t.Helper()
	_, err := db.Pool.Exec(context.Background(),
		`INSERT INTO matches (id, team_a, team_b, venue, format, overs_per_side, start_time, status)
		 VALUES ($1, 'India', 'Australia', 'MCG', 'T20I', 20, NOW() + INTERVAL '12 hours', $2)
		 ON CONFLICT (id) DO UPDATE SET status = $2`,
		matchID, status,
	)
	if err != nil {
		t.Fatalf("failed to create test match: %v", err)
	}
}

func mockAuth(firebaseUID string) gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Set("userID", firebaseUID)
		c.Next()
	}
}

func TestSubmitPrediction_TeamTotal_Success(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-1"
	userID := createTestUser(t, uid, "pred1@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-001", "scheduled")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)

	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-001",
		"prediction_type": "TEAM_TOTAL",
		"predicted_value":  150,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusCreated {
		t.Fatalf("expected 201, got %d; body: %s", w.Code, w.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	pred := resp["prediction"].(map[string]interface{})
	if pred["prediction_type"] != "TEAM_TOTAL" {
		t.Errorf("expected TEAM_TOTAL, got %v", pred["prediction_type"])
	}
}

func TestSubmitPrediction_Duplicate(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-2"
	userID := createTestUser(t, uid, "pred2@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-002", "scheduled")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)

	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-002",
		"prediction_type": "TEAM_TOTAL",
		"predicted_value":  150,
	})

	// First submit
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusCreated {
		t.Fatalf("first submit: expected 201, got %d; body: %s", w.Code, w.Body.String())
	}

	// Duplicate submit
	req2 := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req2.Header.Set("Content-Type", "application/json")
	w2 := httptest.NewRecorder()
	r.ServeHTTP(w2, req2)

	if w2.Code != http.StatusConflict {
		t.Errorf("duplicate: expected 409, got %d; body: %s", w2.Code, w2.Body.String())
	}
}

func TestSubmitPrediction_NotGroupMember(t *testing.T) {
	setupTestDB(t)
	hostUID := "firebase-pred-host"
	nonMemberUID := "firebase-pred-nonmember"
	hostID := createTestUser(t, hostUID, "predhost@example.com")
	createTestUser(t, nonMemberUID, "nonmember@example.com")
	groupID := createTestGroup(t, hostID)
	createTestMatch(t, "PRED-MATCH-003", "scheduled")

	r := gin.New()
	r.Use(mockAuth(nonMemberUID))
	r.POST("/predictions", SubmitPredictionHandler)

	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-003",
		"prediction_type": "TEAM_TOTAL",
		"predicted_value":  150,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusForbidden {
		t.Errorf("expected 403, got %d; body: %s", w.Code, w.Body.String())
	}
}

func TestSubmitPrediction_InvalidType(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-4"
	userID := createTestUser(t, uid, "pred4@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-004", "scheduled")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)

	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-004",
		"prediction_type": "INVALID",
		"predicted_value":  150,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d; body: %s", w.Code, w.Body.String())
	}
}

func TestSubmitPrediction_OverMissingNumber(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-5"
	userID := createTestUser(t, uid, "pred5@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-005", "live")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)

	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-005",
		"prediction_type": "OVER",
		"predicted_value":  6,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d; body: %s", w.Code, w.Body.String())
	}
}

func TestSubmitPrediction_OverOutOfRange(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-6"
	userID := createTestUser(t, uid, "pred6@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-006", "live")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)

	overNum := 5
	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-006",
		"prediction_type": "OVER",
		"over_number":     overNum,
		"predicted_value":  37,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d; body: %s", w.Code, w.Body.String())
	}
}

func TestGetMatchPredictions_Success(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-7"
	userID := createTestUser(t, uid, "pred7@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-007", "scheduled")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)
	r.GET("/matches/:matchId/predictions", GetMatchPredictionsHandler)

	// Submit a prediction
	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-007",
		"prediction_type": "TEAM_TOTAL",
		"predicted_value":  180,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	// Get predictions
	getReq := httptest.NewRequest(http.MethodGet, "/matches/PRED-MATCH-007/predictions", nil)
	w2 := httptest.NewRecorder()
	r.ServeHTTP(w2, getReq)

	if w2.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d; body: %s", w2.Code, w2.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w2.Body.Bytes(), &resp)
	preds := resp["predictions"].([]interface{})
	if len(preds) != 1 {
		t.Errorf("expected 1 prediction, got %d", len(preds))
	}
}

func TestSubmitPrediction_TeamTotalClosedAfterToss(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-pred-8"
	userID := createTestUser(t, uid, "pred8@example.com")
	groupID := createTestGroup(t, userID)
	createTestMatch(t, "PRED-MATCH-008", "toss")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/predictions", SubmitPredictionHandler)

	body, _ := json.Marshal(map[string]interface{}{
		"group_id":        groupID,
		"match_id":        "PRED-MATCH-008",
		"prediction_type": "TEAM_TOTAL",
		"predicted_value":  150,
	})
	req := httptest.NewRequest(http.MethodPost, "/predictions", bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d; body: %s", w.Code, w.Body.String())
	}
}
