package match

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gin-gonic/gin"
)

func setupAdminRouter(source *MockSource) *gin.Engine {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	r.PUT("/api/admin/matches/:matchId/state", UpdateMatchStateHandler(source))
	r.POST("/api/admin/matches/:matchId/advance-over", AdvanceOverHandler(source))
	return r
}

func TestUpdateMatchState_Success(t *testing.T) {
	source := NewMockSource()
	r := setupAdminRouter(source)

	body, _ := json.Marshal(updateStateRequest{
		Status:       "live",
		CurrentOver:  5,
		Score:        `{"india":{"runs":42}}`,
		LastOverRuns: 8,
	})

	req := httptest.NewRequest(http.MethodPut, "/api/admin/matches/WC2026-FINAL-001/state", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d: %s", w.Code, w.Body.String())
	}

	source.mu.RLock()
	state := source.States["WC2026-FINAL-001"]
	source.mu.RUnlock()

	if state.Status != "live" {
		t.Errorf("expected status live, got %s", state.Status)
	}
	if state.CurrentOver != 5 {
		t.Errorf("expected over 5, got %f", state.CurrentOver)
	}
	if state.LastOverRuns != 8 {
		t.Errorf("expected last_over_runs 8, got %d", state.LastOverRuns)
	}
}

func TestUpdateMatchState_InvalidStatus(t *testing.T) {
	source := NewMockSource()
	r := setupAdminRouter(source)

	body, _ := json.Marshal(updateStateRequest{
		Status:      "invalid",
		CurrentOver: 0,
		Score:       "{}",
	})

	req := httptest.NewRequest(http.MethodPut, "/api/admin/matches/WC2026-FINAL-001/state", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Fatalf("expected 400, got %d", w.Code)
	}
}

func TestUpdateMatchState_InvalidOver(t *testing.T) {
	source := NewMockSource()
	r := setupAdminRouter(source)

	body, _ := json.Marshal(updateStateRequest{
		Status:      "live",
		CurrentOver: 50,
		Score:       "{}",
	})

	req := httptest.NewRequest(http.MethodPut, "/api/admin/matches/WC2026-FINAL-001/state", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Fatalf("expected 400, got %d", w.Code)
	}
}

func TestUpdateMatchState_UnknownMatch(t *testing.T) {
	source := NewMockSource()
	r := setupAdminRouter(source)

	body, _ := json.Marshal(updateStateRequest{
		Status:      "live",
		CurrentOver: 1,
		Score:       "{}",
	})

	req := httptest.NewRequest(http.MethodPut, "/api/admin/matches/UNKNOWN/state", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusNotFound {
		t.Fatalf("expected 404, got %d", w.Code)
	}
}

func TestAdvanceOver_Success(t *testing.T) {
	source := NewMockSource()
	source.States["WC2026-FINAL-001"].Status = "live"
	source.States["WC2026-FINAL-001"].CurrentOver = 3
	r := setupAdminRouter(source)

	body, _ := json.Marshal(advanceOverRequest{RunsScored: 7, BattingTeam: "india", Wickets: 1})

	req := httptest.NewRequest(http.MethodPost, "/api/admin/matches/WC2026-FINAL-001/advance-over", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d: %s", w.Code, w.Body.String())
	}

	source.mu.RLock()
	state := source.States["WC2026-FINAL-001"]
	source.mu.RUnlock()

	if state.CurrentOver != 4 {
		t.Errorf("expected over 4, got %f", state.CurrentOver)
	}
	if state.LastOverRuns != 7 {
		t.Errorf("expected last_over_runs 7, got %d", state.LastOverRuns)
	}
	if state.Score == "{}" || state.Score == "" {
		t.Errorf("expected score to be updated, got %s", state.Score)
	}
}

func TestAdvanceOver_AccumulatesScore(t *testing.T) {
	source := NewMockSource()
	source.States["WC2026-FINAL-001"].Status = "live"
	source.States["WC2026-FINAL-001"].CurrentOver = 0
	source.States["WC2026-FINAL-001"].Score = "{}"
	r := setupAdminRouter(source)

	// Advance over 1: india scores 8 runs, 0 wickets
	body, _ := json.Marshal(advanceOverRequest{RunsScored: 8, BattingTeam: "india"})
	req := httptest.NewRequest(http.MethodPost, "/api/admin/matches/WC2026-FINAL-001/advance-over", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)
	if w.Code != http.StatusOK {
		t.Fatalf("advance 1: expected 200, got %d", w.Code)
	}

	// Advance over 2: india scores 12 runs, 1 wicket
	body, _ = json.Marshal(advanceOverRequest{RunsScored: 12, BattingTeam: "india", Wickets: 1})
	req = httptest.NewRequest(http.MethodPost, "/api/admin/matches/WC2026-FINAL-001/advance-over", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w = httptest.NewRecorder()
	r.ServeHTTP(w, req)
	if w.Code != http.StatusOK {
		t.Fatalf("advance 2: expected 200, got %d", w.Code)
	}

	source.mu.RLock()
	state := source.States["WC2026-FINAL-001"]
	source.mu.RUnlock()

	// Parse score and verify accumulation
	var scores map[string]struct {
		Runs    int `json:"runs"`
		Wickets int `json:"wickets"`
	}
	if err := json.Unmarshal([]byte(state.Score), &scores); err != nil {
		t.Fatalf("failed to parse score JSON: %v", err)
	}
	india := scores["india"]
	if india.Runs != 20 {
		t.Errorf("expected india runs 20, got %d", india.Runs)
	}
	if india.Wickets != 1 {
		t.Errorf("expected india wickets 1, got %d", india.Wickets)
	}

	// Verify over history
	if len(state.OverHistory) != 2 {
		t.Fatalf("expected 2 over history entries, got %d", len(state.OverHistory))
	}
	if state.OverHistory[0].Over != 1 || state.OverHistory[0].Runs != 8 {
		t.Errorf("over 1: expected {1, 8}, got %+v", state.OverHistory[0])
	}
	if state.OverHistory[1].Over != 2 || state.OverHistory[1].Runs != 12 {
		t.Errorf("over 2: expected {2, 12}, got %+v", state.OverHistory[1])
	}
}

func TestAdvanceOver_InvalidRuns(t *testing.T) {
	source := NewMockSource()
	r := setupAdminRouter(source)

	body, _ := json.Marshal(advanceOverRequest{RunsScored: 50})

	req := httptest.NewRequest(http.MethodPost, "/api/admin/matches/WC2026-FINAL-001/advance-over", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Fatalf("expected 400, got %d", w.Code)
	}
}

func TestAdvanceOver_UnknownMatch(t *testing.T) {
	source := NewMockSource()
	r := setupAdminRouter(source)

	body, _ := json.Marshal(advanceOverRequest{RunsScored: 5})

	req := httptest.NewRequest(http.MethodPost, "/api/admin/matches/UNKNOWN/advance-over", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusNotFound {
		t.Fatalf("expected 404, got %d", w.Code)
	}
}
