package auth

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/sumit/overcast/pkg/db"
)

// GetDBUserID resolves a Firebase UID to the internal database user UUID.
func GetDBUserID(ctx context.Context, firebaseUID string) (string, error) {
	var userID string
	err := db.Pool.QueryRow(ctx,
		`SELECT id FROM users WHERE firebase_uid = $1`, firebaseUID,
	).Scan(&userID)
	if err == pgx.ErrNoRows {
		return "", fmt.Errorf("user not found for firebase uid: %s", firebaseUID)
	}
	if err != nil {
		return "", fmt.Errorf("failed to lookup user: %w", err)
	}
	return userID, nil
}
