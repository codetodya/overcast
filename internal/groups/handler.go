package groups

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/jackc/pgx/v5"
	"github.com/sumit/overcast/internal/auth"
	"github.com/sumit/overcast/pkg/db"
)

// CreateRequest is the payload for creating a group.
type CreateRequest struct {
	Name string `json:"name" binding:"required"`
}

// GroupResponse represents a group in API responses.
type GroupResponse struct {
	ID         string    `json:"id"`
	Name       string    `json:"name"`
	InviteCode string    `json:"invite_code"`
	CreatedBy  string    `json:"created_by"`
	CreatedAt  time.Time `json:"created_at"`
}

// MemberResponse represents a group member in API responses.
type MemberResponse struct {
	UserID      string    `json:"user_id"`
	DisplayName string    `json:"display_name"`
	AvatarURL   *string   `json:"avatar_url"`
	Role        string    `json:"role"`
	JoinedAt    time.Time `json:"joined_at"`
}

func generateInviteCode() (string, error) {
	b := make([]byte, 3)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return hex.EncodeToString(b), nil
}

// CreateGroupHandler creates a new group and adds the creator as host.
// POST /groups
func CreateGroupHandler(c *gin.Context) {
	firebaseUID, _ := c.Get("userID")
	userID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	var req CreateRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "name is required"})
		return
	}

	code, err := generateInviteCode()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to generate invite code"})
		return
	}

	tx, err := db.Pool.Begin(c.Request.Context())
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	defer tx.Rollback(c.Request.Context())

	var group GroupResponse
	err = tx.QueryRow(c.Request.Context(),
		`INSERT INTO groups (name, invite_code, created_by)
		 VALUES ($1, $2, $3)
		 RETURNING id, name, invite_code, created_by, created_at`,
		req.Name, code, userID,
	).Scan(&group.ID, &group.Name, &group.InviteCode, &group.CreatedBy, &group.CreatedAt)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create group"})
		return
	}

	_, err = tx.Exec(c.Request.Context(),
		`INSERT INTO group_members (group_id, user_id, role) VALUES ($1, $2, 'host')`,
		group.ID, userID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to add host"})
		return
	}

	if err := tx.Commit(c.Request.Context()); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"group": group})
}

// ListGroupsHandler returns groups the current user belongs to.
// GET /groups
func ListGroupsHandler(c *gin.Context) {
	firebaseUID, _ := c.Get("userID")
	userID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	rows, err := db.Pool.Query(c.Request.Context(),
		`SELECT g.id, g.name, g.invite_code, g.created_by, g.created_at
		 FROM groups g
		 JOIN group_members gm ON g.id = gm.group_id
		 WHERE gm.user_id = $1
		 ORDER BY g.created_at DESC`, userID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	defer rows.Close()

	groups := []GroupResponse{}
	for rows.Next() {
		var g GroupResponse
		if err := rows.Scan(&g.ID, &g.Name, &g.InviteCode, &g.CreatedBy, &g.CreatedAt); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
			return
		}
		groups = append(groups, g)
	}

	c.JSON(http.StatusOK, gin.H{"groups": groups})
}

// GetGroupHandler returns a single group by ID.
// GET /groups/:groupId
func GetGroupHandler(c *gin.Context) {
	groupID := c.Param("groupId")

	var group GroupResponse
	err := db.Pool.QueryRow(c.Request.Context(),
		`SELECT id, name, invite_code, created_by, created_at
		 FROM groups WHERE id = $1`, groupID,
	).Scan(&group.ID, &group.Name, &group.InviteCode, &group.CreatedBy, &group.CreatedAt)
	if err == pgx.ErrNoRows {
		c.JSON(http.StatusNotFound, gin.H{"error": "group not found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"group": group})
}

// JoinGroupHandler adds the current user to a group via invite code.
// POST /groups/:groupId/join
func JoinGroupHandler(c *gin.Context) {
	groupID := c.Param("groupId")
	firebaseUID, _ := c.Get("userID")
	userID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	var req struct {
		InviteCode string `json:"invite_code" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invite_code is required"})
		return
	}

	// Verify group exists and invite code matches
	var storedCode string
	err = db.Pool.QueryRow(c.Request.Context(),
		`SELECT invite_code FROM groups WHERE id = $1`, groupID,
	).Scan(&storedCode)
	if err == pgx.ErrNoRows {
		c.JSON(http.StatusNotFound, gin.H{"error": "group not found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	if storedCode != req.InviteCode {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid invite code"})
		return
	}

	// Check member count (max 50)
	var count int
	err = db.Pool.QueryRow(c.Request.Context(),
		`SELECT COUNT(*) FROM group_members WHERE group_id = $1`, groupID,
	).Scan(&count)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	if count >= 50 {
		c.JSON(http.StatusConflict, gin.H{"error": "group is full (max 50 members)"})
		return
	}

	_, err = db.Pool.Exec(c.Request.Context(),
		`INSERT INTO group_members (group_id, user_id, role)
		 VALUES ($1, $2, 'member')
		 ON CONFLICT (group_id, user_id) DO NOTHING`, groupID, userID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to join group"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "joined group"})
}

// LeaveGroupHandler removes the current user from a group.
// DELETE /groups/:groupId/leave
func LeaveGroupHandler(c *gin.Context) {
	groupID := c.Param("groupId")
	firebaseUID, _ := c.Get("userID")
	userID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	// Prevent host from leaving
	var role string
	err = db.Pool.QueryRow(c.Request.Context(),
		`SELECT role FROM group_members WHERE group_id = $1 AND user_id = $2`,
		groupID, userID,
	).Scan(&role)
	if err == pgx.ErrNoRows {
		c.JSON(http.StatusNotFound, gin.H{"error": "not a member of this group"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	if role == "host" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "host cannot leave the group"})
		return
	}

	_, err = db.Pool.Exec(c.Request.Context(),
		`DELETE FROM group_members WHERE group_id = $1 AND user_id = $2`,
		groupID, userID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "left group"})
}

// GetGroupMembersHandler returns all members of a group.
// GET /groups/:groupId/members
func GetGroupMembersHandler(c *gin.Context) {
	groupID := c.Param("groupId")

	rows, err := db.Pool.Query(c.Request.Context(),
		`SELECT u.id, u.display_name, u.avatar_url, gm.role, gm.joined_at
		 FROM group_members gm
		 JOIN users u ON u.id = gm.user_id
		 WHERE gm.group_id = $1
		 ORDER BY gm.joined_at`, groupID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	defer rows.Close()

	members := []MemberResponse{}
	for rows.Next() {
		var m MemberResponse
		if err := rows.Scan(&m.UserID, &m.DisplayName, &m.AvatarURL, &m.Role, &m.JoinedAt); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
			return
		}
		members = append(members, m)
	}

	c.JSON(http.StatusOK, gin.H{"members": members})
}

// RemoveMemberHandler removes a member from a group (host only).
// DELETE /groups/:groupId/members/:userId
func RemoveMemberHandler(c *gin.Context) {
	groupID := c.Param("groupId")
	targetUserID := c.Param("userId")

	firebaseUID, _ := c.Get("userID")
	callerID, err := auth.GetDBUserID(c.Request.Context(), firebaseUID.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "user not found"})
		return
	}

	// Verify caller is host
	var callerRole string
	err = db.Pool.QueryRow(c.Request.Context(),
		`SELECT role FROM group_members WHERE group_id = $1 AND user_id = $2`,
		groupID, callerID,
	).Scan(&callerRole)
	if err != nil || callerRole != "host" {
		c.JSON(http.StatusForbidden, gin.H{"error": "only host can remove members"})
		return
	}

	// Cannot remove self (host)
	if callerID == targetUserID {
		c.JSON(http.StatusBadRequest, gin.H{"error": "host cannot remove themselves"})
		return
	}

	tag, err := db.Pool.Exec(context.Background(),
		`DELETE FROM group_members WHERE group_id = $1 AND user_id = $2`,
		groupID, targetUserID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "internal error"})
		return
	}
	if tag.RowsAffected() == 0 {
		c.JSON(http.StatusNotFound, gin.H{"error": "member not found"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "member removed"})
}
