package push

import (
	"context"
	"fmt"
	"log"
	"sync"

	firebase "firebase.google.com/go/v4"
	"firebase.google.com/go/v4/messaging"
	"github.com/sumit/overcast/pkg/db"
)

var (
	fcmClient *messaging.Client
	fcmOnce   sync.Once
	fcmErr    error
)

func getClient() (*messaging.Client, error) {
	fcmOnce.Do(func() {
		app, err := firebase.NewApp(context.Background(), nil)
		if err != nil {
			fcmErr = fmt.Errorf("failed to init firebase app: %w", err)
			return
		}
		client, err := app.Messaging(context.Background())
		if err != nil {
			fcmErr = fmt.Errorf("failed to get messaging client: %w", err)
			return
		}
		fcmClient = client
	})
	return fcmClient, fcmErr
}

// SendToUser sends a push notification to a single user by their DB user ID.
func SendToUser(ctx context.Context, userID, title, body string) error {
	var fcmToken *string
	err := db.Pool.QueryRow(ctx,
		`SELECT fcm_token FROM users WHERE id = $1`, userID,
	).Scan(&fcmToken)
	if err != nil || fcmToken == nil {
		return fmt.Errorf("no FCM token for user %s", userID)
	}

	client, err := getClient()
	if err != nil {
		return err
	}

	msg := &messaging.Message{
		Token: *fcmToken,
		Notification: &messaging.Notification{
			Title: title,
			Body:  body,
		},
	}

	_, err = client.Send(ctx, msg)
	return err
}

// SendToGroup sends a push notification to all members of a group.
func SendToGroup(ctx context.Context, groupID, title, body string) {
	rows, err := db.Pool.Query(ctx,
		`SELECT u.fcm_token FROM group_members gm
		 JOIN users u ON u.id = gm.user_id
		 WHERE gm.group_id = $1 AND u.fcm_token IS NOT NULL`, groupID,
	)
	if err != nil {
		log.Printf("failed to query group members for push: %v", err)
		return
	}
	defer rows.Close()

	client, clientErr := getClient()
	if clientErr != nil {
		log.Printf("FCM client unavailable: %v", clientErr)
		return
	}

	for rows.Next() {
		var token string
		if err := rows.Scan(&token); err != nil {
			continue
		}
		msg := &messaging.Message{
			Token: token,
			Notification: &messaging.Notification{
				Title: title,
				Body:  body,
			},
		}
		if _, err := client.Send(ctx, msg); err != nil {
			log.Printf("failed to send push to token: %v", err)
		}
	}
}
