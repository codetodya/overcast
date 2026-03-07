# OverCast

## Stack
- Backend: Go (Gin router, Gorilla WebSocket)
- Frontend: Flutter
- DB: PostgreSQL + Redis
- Auth: Firebase Auth (Google OAuth + email/password)
- Push: Firebase Cloud Messaging

## Backend Structure
/cmd/server, /internal/auth, /internal/match, /internal/prediction,
/internal/scoring, /internal/leaderboard, /internal/ws, /internal/push,
/pkg/db, /migrations

## Flutter Structure
lib/features/{auth,groups,match,prediction,leaderboard}
lib/core/{websocket,api}

## Commands
- `go run ./cmd/server` — start Go server
- `flutter run` — start Flutter app
- `go test ./...` — run all tests
- `make migrate` — run DB migrations

## Conventions
- All prediction submitted_at set server-side only
- Predictions are immutable post-submit
- WebSocket hub pattern: one hub per match
- Redis sorted sets for leaderboards
- Reject over predictions with 3s buffer after over starts

## Seeded Match
match_id: WC2026-FINAL-001
India vs New Zealand, 2026-03-08T13:30:00+05:30, T20I