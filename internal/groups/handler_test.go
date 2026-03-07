package groups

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

	_, err := db.Pool.Exec(context.Background(), `
		CREATE TABLE IF NOT EXISTS users (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			firebase_uid VARCHAR(128) UNIQUE NOT NULL,
			email VARCHAR(255) UNIQUE NOT NULL,
			display_name VARCHAR(100) NOT NULL,
			avatar_url TEXT,
			fcm_token TEXT,
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)
	`)
	if err != nil {
		t.Fatalf("failed to create users table: %v", err)
	}

	_, err = db.Pool.Exec(context.Background(), `
		CREATE TABLE IF NOT EXISTS groups (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			name VARCHAR(100) NOT NULL,
			invite_code VARCHAR(20) UNIQUE NOT NULL,
			created_by UUID NOT NULL REFERENCES users(id),
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		)
	`)
	if err != nil {
		t.Fatalf("failed to create groups table: %v", err)
	}

	_, err = db.Pool.Exec(context.Background(), `
		CREATE TABLE IF NOT EXISTS group_members (
			id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
			group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
			user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
			role VARCHAR(20) NOT NULL DEFAULT 'member',
			joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			UNIQUE(group_id, user_id)
		)
	`)
	if err != nil {
		t.Fatalf("failed to create group_members table: %v", err)
	}

	t.Cleanup(func() {
		db.Pool.Exec(context.Background(), `DELETE FROM group_members`)
		db.Pool.Exec(context.Background(), `DELETE FROM groups`)
		db.Pool.Exec(context.Background(), `DELETE FROM users`)
		db.Close()
	})
}

func createTestUser(t *testing.T, firebaseUID, email string) string {
	t.Helper()
	var userID string
	err := db.Pool.QueryRow(context.Background(),
		`INSERT INTO users (firebase_uid, email, display_name)
		 VALUES ($1, $2, $3)
		 ON CONFLICT (firebase_uid) DO UPDATE SET email = EXCLUDED.email
		 RETURNING id`,
		firebaseUID, email, "Test User",
	).Scan(&userID)
	if err != nil {
		t.Fatalf("failed to create test user: %v", err)
	}
	return userID
}

func mockAuth(firebaseUID string) gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Set("userID", firebaseUID)
		c.Next()
	}
}

func TestCreateGroup_Success(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-test-1"
	createTestUser(t, uid, "host@example.com")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/groups", CreateGroupHandler)

	body := `{"name": "Test Group"}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusCreated {
		t.Fatalf("expected 201, got %d; body: %s", w.Code, w.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	group := resp["group"].(map[string]interface{})
	if group["name"] != "Test Group" {
		t.Errorf("expected name 'Test Group', got %v", group["name"])
	}
	if group["invite_code"] == nil || group["invite_code"] == "" {
		t.Error("expected non-empty invite_code")
	}
}

func TestCreateGroup_MissingName(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-test-2"
	createTestUser(t, uid, "host2@example.com")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.POST("/groups", CreateGroupHandler)

	body := `{}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d", w.Code)
	}
}

func TestListGroups_Empty(t *testing.T) {
	setupTestDB(t)
	uid := "firebase-test-3"
	createTestUser(t, uid, "lister@example.com")

	r := gin.New()
	r.Use(mockAuth(uid))
	r.GET("/groups", ListGroupsHandler)

	req := httptest.NewRequest(http.MethodGet, "/groups", nil)
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d; body: %s", w.Code, w.Body.String())
	}

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	groups := resp["groups"].([]interface{})
	if len(groups) != 0 {
		t.Errorf("expected 0 groups, got %d", len(groups))
	}
}

func TestJoinGroup_Success(t *testing.T) {
	setupTestDB(t)
	hostUID := "firebase-host"
	memberUID := "firebase-member"
	createTestUser(t, hostUID, "host@example.com")
	createTestUser(t, memberUID, "member@example.com")

	r := gin.New()

	// Create group as host
	r.Use(mockAuth(hostUID))
	r.POST("/groups", CreateGroupHandler)

	body := `{"name": "Join Test"}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	group := resp["group"].(map[string]interface{})
	groupID := group["id"].(string)
	inviteCode := group["invite_code"].(string)

	// Join as member
	r2 := gin.New()
	r2.Use(mockAuth(memberUID))
	r2.POST("/groups/:groupId/join", JoinGroupHandler)

	joinBody, _ := json.Marshal(map[string]string{"invite_code": inviteCode})
	joinReq := httptest.NewRequest(http.MethodPost, "/groups/"+groupID+"/join", bytes.NewBuffer(joinBody))
	joinReq.Header.Set("Content-Type", "application/json")
	w2 := httptest.NewRecorder()
	r2.ServeHTTP(w2, joinReq)

	if w2.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d; body: %s", w2.Code, w2.Body.String())
	}
}

func TestJoinGroup_InvalidCode(t *testing.T) {
	setupTestDB(t)
	hostUID := "firebase-host-2"
	memberUID := "firebase-member-2"
	createTestUser(t, hostUID, "host3@example.com")
	createTestUser(t, memberUID, "member3@example.com")

	// Create group
	r := gin.New()
	r.Use(mockAuth(hostUID))
	r.POST("/groups", CreateGroupHandler)

	body := `{"name": "Code Test"}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	groupID := resp["group"].(map[string]interface{})["id"].(string)

	// Join with wrong code
	r2 := gin.New()
	r2.Use(mockAuth(memberUID))
	r2.POST("/groups/:groupId/join", JoinGroupHandler)

	joinBody := `{"invite_code": "WRONG1"}`
	joinReq := httptest.NewRequest(http.MethodPost, "/groups/"+groupID+"/join", bytes.NewBufferString(joinBody))
	joinReq.Header.Set("Content-Type", "application/json")
	w2 := httptest.NewRecorder()
	r2.ServeHTTP(w2, joinReq)

	if w2.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d", w2.Code)
	}
}

func TestLeaveGroup_HostCannotLeave(t *testing.T) {
	setupTestDB(t)
	hostUID := "firebase-host-3"
	createTestUser(t, hostUID, "host4@example.com")

	r := gin.New()
	r.Use(mockAuth(hostUID))
	r.POST("/groups", CreateGroupHandler)
	r.DELETE("/groups/:groupId/leave", LeaveGroupHandler)

	body := `{"name": "Leave Test"}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	groupID := resp["group"].(map[string]interface{})["id"].(string)

	leaveReq := httptest.NewRequest(http.MethodDelete, "/groups/"+groupID+"/leave", nil)
	w2 := httptest.NewRecorder()
	r.ServeHTTP(w2, leaveReq)

	if w2.Code != http.StatusBadRequest {
		t.Errorf("expected 400, got %d; body: %s", w2.Code, w2.Body.String())
	}
}

func TestGetGroupMembers_Success(t *testing.T) {
	setupTestDB(t)
	hostUID := "firebase-host-4"
	createTestUser(t, hostUID, "host5@example.com")

	r := gin.New()
	r.Use(mockAuth(hostUID))
	r.POST("/groups", CreateGroupHandler)
	r.GET("/groups/:groupId/members", GetGroupMembersHandler)

	body := `{"name": "Members Test"}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	groupID := resp["group"].(map[string]interface{})["id"].(string)

	membersReq := httptest.NewRequest(http.MethodGet, "/groups/"+groupID+"/members", nil)
	w2 := httptest.NewRecorder()
	r.ServeHTTP(w2, membersReq)

	if w2.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d; body: %s", w2.Code, w2.Body.String())
	}

	var membersResp map[string]interface{}
	json.Unmarshal(w2.Body.Bytes(), &membersResp)
	members := membersResp["members"].([]interface{})
	if len(members) != 1 {
		t.Errorf("expected 1 member (host), got %d", len(members))
	}
}

func TestRemoveMember_HostOnly(t *testing.T) {
	setupTestDB(t)
	hostUID := "firebase-host-5"
	memberUID := "firebase-member-5"
	createTestUser(t, hostUID, "host6@example.com")
	memberDBID := createTestUser(t, memberUID, "member6@example.com")

	// Create group
	r := gin.New()
	r.Use(mockAuth(hostUID))
	r.POST("/groups", CreateGroupHandler)

	body := `{"name": "Remove Test"}`
	req := httptest.NewRequest(http.MethodPost, "/groups", bytes.NewBufferString(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)

	var resp map[string]interface{}
	json.Unmarshal(w.Body.Bytes(), &resp)
	group := resp["group"].(map[string]interface{})
	groupID := group["id"].(string)
	inviteCode := group["invite_code"].(string)

	// Join as member
	r2 := gin.New()
	r2.Use(mockAuth(memberUID))
	r2.POST("/groups/:groupId/join", JoinGroupHandler)

	joinBody, _ := json.Marshal(map[string]string{"invite_code": inviteCode})
	joinReq := httptest.NewRequest(http.MethodPost, "/groups/"+groupID+"/join", bytes.NewBuffer(joinBody))
	joinReq.Header.Set("Content-Type", "application/json")
	w2 := httptest.NewRecorder()
	r2.ServeHTTP(w2, joinReq)

	// Member tries to remove host — should fail
	r3 := gin.New()
	r3.Use(mockAuth(memberUID))
	r3.DELETE("/groups/:groupId/members/:userId", RemoveMemberHandler)

	removeReq := httptest.NewRequest(http.MethodDelete, "/groups/"+groupID+"/members/"+memberDBID, nil)
	w3 := httptest.NewRecorder()
	r3.ServeHTTP(w3, removeReq)

	if w3.Code != http.StatusForbidden {
		t.Errorf("expected 403, got %d; body: %s", w3.Code, w3.Body.String())
	}

	// Host removes member — should succeed
	r4 := gin.New()
	r4.Use(mockAuth(hostUID))
	r4.DELETE("/groups/:groupId/members/:userId", RemoveMemberHandler)

	removeReq2 := httptest.NewRequest(http.MethodDelete, "/groups/"+groupID+"/members/"+memberDBID, nil)
	w4 := httptest.NewRecorder()
	r4.ServeHTTP(w4, removeReq2)

	if w4.Code != http.StatusOK {
		t.Errorf("expected 200, got %d; body: %s", w4.Code, w4.Body.String())
	}
}
