package waitlist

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

	// Create waitlist table for tests
	_, err := db.Pool.Exec(context.Background(), `
		CREATE TABLE IF NOT EXISTS waitlist (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			email VARCHAR(255) UNIQUE NOT NULL,
			referral_code VARCHAR(8) UNIQUE NOT NULL,
			referred_by VARCHAR(8) REFERENCES waitlist(referral_code),
			position INTEGER NOT NULL,
			signed_up_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)
	`)
	if err != nil {
		t.Fatalf("failed to create waitlist table: %v", err)
	}

	t.Cleanup(func() {
		db.Pool.Exec(context.Background(), `DELETE FROM waitlist`)
		db.Close()
	})
}

func TestJoinHandler_MissingEmail(t *testing.T) {
	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		t.Skip("TEST_DATABASE_URL not set, skipping integration test")
	}
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)

	body := `{}`
	req := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d", w.Code)
	}
}

func TestJoinHandler_InvalidEmail(t *testing.T) {
	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		t.Skip("TEST_DATABASE_URL not set, skipping integration test")
	}
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)

	body := `{"email": "not-an-email"}`
	req := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d", w.Code)
	}
}

func TestJoinHandler_Success(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)

	body := `{"email": "test@example.com"}`
	req := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusCreated {
		t.Errorf("expected 201, got %d; body: %s", w.Code, w.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	wl, ok := resp["waitlist"].(map[string]interface{})
	if !ok {
		t.Fatal("missing waitlist in response")
	}
	if wl["email"] != "test@example.com" {
		t.Errorf("expected email test@example.com, got %v", wl["email"])
	}
	if wl["referral_code"] == nil || wl["referral_code"] == "" {
		t.Error("expected non-empty referral_code")
	}
	if wl["position"] != float64(1) {
		t.Errorf("expected position 1, got %v", wl["position"])
	}
}

func TestJoinHandler_Duplicate(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)

	body := `{"email": "dup@example.com"}`

	// First join
	req := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusCreated {
		t.Fatalf("first join: expected 201, got %d", w.Code)
	}

	// Second join — should return 200 with "already on waitlist"
	req2 := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body))
	req2.Header.Set("Content-Type", "application/json")
	w2 := httptest.NewRecorder()
	r.ServeHTTP(w2, req2)

	if w2.Code != http.StatusOK {
		t.Errorf("duplicate join: expected 200, got %d", w2.Code)
	}
}

func TestJoinHandler_Referral(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)

	// First user joins
	body1 := `{"email": "referrer@example.com"}`
	req1 := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body1))
	req1.Header.Set("Content-Type", "application/json")
	w1 := httptest.NewRecorder()
	r.ServeHTTP(w1, req1)

	var resp1 map[string]interface{}
	json.Unmarshal(w1.Body.Bytes(), &resp1)
	refCode := resp1["waitlist"].(map[string]interface{})["referral_code"].(string)

	// Add a few more users so referrer has a position > 1
	for i := 0; i < 5; i++ {
		body := map[string]string{"email": "filler" + string(rune('a'+i)) + "@example.com"}
		b, _ := json.Marshal(body)
		req := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBuffer(b))
		req.Header.Set("Content-Type", "application/json")
		w := httptest.NewRecorder()
		r.ServeHTTP(w, req)
	}

	// Get referrer's position before referral
	var posBefore int
	db.Pool.QueryRow(context.Background(),
		`SELECT position FROM waitlist WHERE email = 'referrer@example.com'`,
	).Scan(&posBefore)

	// New user joins with referral
	body2 := `{"email": "referred@example.com", "referred_by": "` + refCode + `"}`
	req2 := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body2))
	req2.Header.Set("Content-Type", "application/json")
	w2 := httptest.NewRecorder()
	r.ServeHTTP(w2, req2)

	if w2.Code != http.StatusCreated {
		t.Fatalf("referral join: expected 201, got %d; body: %s", w2.Code, w2.Body.String())
	}

	// Check referrer's position improved by 5
	var posAfter int
	db.Pool.QueryRow(context.Background(),
		`SELECT position FROM waitlist WHERE email = 'referrer@example.com'`,
	).Scan(&posAfter)

	expectedPos := posBefore - 5
	if expectedPos < 1 {
		expectedPos = 1
	}
	if posAfter != expectedPos {
		t.Errorf("expected referrer position %d, got %d", expectedPos, posAfter)
	}
}

func TestJoinHandler_InvalidReferral(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)

	body := `{"email": "new@example.com", "referred_by": "BADCODE1"}`
	req := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400 for bad referral code, got %d", w.Code)
	}
}

func TestPositionHandler_NotFound(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.GET("/waitlist", PositionHandler)

	req := httptest.NewRequest(http.MethodGet, "/waitlist?email=nobody@example.com", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusNotFound {
		t.Errorf("expected 404, got %d", w.Code)
	}
}

func TestPositionHandler_MissingEmail(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.GET("/waitlist", PositionHandler)

	req := httptest.NewRequest(http.MethodGet, "/waitlist", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d", w.Code)
	}
}

func TestPositionHandler_Success(t *testing.T) {
	setupTestDB(t)

	r := gin.New()
	r.POST("/waitlist", JoinHandler)
	r.GET("/waitlist", PositionHandler)

	// Join first
	joinBody := `{"email": "pos@example.com"}`
	joinReq := httptest.NewRequest(http.MethodPost, "/waitlist", bytes.NewBufferString(joinBody))
	joinReq.Header.Set("Content-Type", "application/json")
	joinW := httptest.NewRecorder()
	r.ServeHTTP(joinW, joinReq)

	// Get position
	req := httptest.NewRequest(http.MethodGet, "/waitlist?email=pos@example.com", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Errorf("expected 200, got %d", w.Code)
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	if resp["total"] == nil {
		t.Error("expected total in response")
	}
}
