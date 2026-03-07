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

## Rules

### Testing
- Every Go function in /internal must have a unit test in a _test.go file
- Every API endpoint must have a functional test using httptest
- Run `go test ./...` after completing each feature — do not proceed if tests fail
- Table-driven tests preferred for scoring engine functions
- Flutter: write widget tests for every prediction card and leaderboard component

### Code Quality
- No function longer than 50 lines — split if needed
- All errors must be handled explicitly, no blank _ ignores on errors
- Every exported function must have a GoDoc comment

### Git
- Commit after each working feature, not at end of session
- Commit message format: feat/fix/test: short description

### Database
- Never write raw SQL outside of /pkg/db
- All queries must use parameterised inputs, no string concatenation

# PRD
You are a senior fullstack engineer. Build CricPredict, a real-time cricket 
score prediction platform. MVP launches March 8 2026 for ICC T20 World Cup 
Final (India vs NZ, Narendra Modi Stadium, 1:30 PM IST).

## Stack
- Frontend: Flutter (iOS + Android, single codebase)
- Backend: Go (Golang) — Gin or Chi router, Gorilla WebSocket
- DB: PostgreSQL + Redis (sessions, live cache, leaderboard)
- Auth: Firebase Auth — Google OAuth primary, email/password fallback
- Live feed: CricAPI/SportRadar — poll every 5s or webhook
- Push: Firebase Cloud Messaging (via Go FCM SDK)
- Hosting: AWS (ECS/Fargate for Go containers), auto-scaling

## Why This Stack
- Flutter: single codebase for Android + iOS, fast UI, great animation support 
  for live prediction cards and leaderboard transitions
- Go: high concurrency via goroutines (ideal for 10k WebSocket connections), 
  low memory footprint, fast JSON marshalling for real-time score pipeline

## Core Data Models (PostgreSQL)
Match: match_id, teams, venue, scheduled_start, status 
       (SCHEDULED→TOSS→LIVE→INNINGS_BREAK→COMPLETED)
Group: group_id, host_id, invite_code (6-char alphanum), max 50 members
User: user_id, display_name, avatar, groups[]
Prediction: prediction_id, user_id, group_id, match_id, type 
            (TEAM_TOTAL|OVER), over_number?, value, submitted_at 
            (server-side immutable), points

## Features (priority order)

1. Auth + Onboarding
   - Firebase Auth SDK in Flutter (Google OAuth + email/password)
   - Go backend validates Firebase ID tokens (JWT verify via Firebase Admin SDK)
   - /waitlist: email capture, queue position, referral link (+5 positions/referral)

2. Groups
   - Create group → generate invite code (6-char) + deep link
   - Join via code/link → auto-join
   - Host: view members, remove members

3. Seeded Match (hardcode)
   match_id: WC2026-FINAL-001
   India vs New Zealand, 2026-03-08T13:30:00+05:30, T20I, 20 overs/side

4. Predictions
   TEAM_TOTAL (pre-match):
     Window: 24h before → closes at toss
     Payload: {team_a_score: int, team_b_score: int}

   OVER (live, rolling):
     After over N ends → window opens for over N+2
     Closes when ball 1 of over N+1 bowled (~60-90s)
     Payload: {over_number: int, predicted_runs: int (0-36)}
     No submit = 0 pts; countdown timer in UI

5. Scoring Engine (pure Go, deterministic)
   Team Total: exact=25, ±5=15, ±10=10, ±20=5, else=0
   Per-Over:   exact=10, ±1=6,  ±3=3,   ±5=1,  else=0
   Bonus:
     3-over streak (±1 each) = +5pts
     5-over streak (±1 each) = +15pts
     Submit within first 15s of window = +1pt
     All 40 overs submitted = +10pts

6. Leaderboard
   Redis sorted set per group; update after every over.
   Show: rank, display_name, avatar, total_pts, accuracy%, streak.
   Final screen: winner animation + full scorecard + share sheet.

## Real-Time Architecture (Go)
CricAPI webhook/poll (5s) 
  → Go ingestion service updates Redis match state 
  → triggers scoring goroutine for completed over 
  → broadcasts via Gorilla WebSocket hub to all group connections
  → Flutter client updates: score display, prediction card, leaderboard

WebSocket hub pattern:
  Hub struct { clients map[*Client]bool, broadcast chan []byte, 
               register/unregister chan *Client }
  One hub per match; clients subscribe by group_id for filtered updates.

## Go Project Structure
/cmd/server          — main entrypoint
/internal/auth       — Firebase token validation middleware
/internal/match      — match state, ingestion, over lifecycle
/internal/prediction — submission handler, validation, immutability
/internal/scoring    — scoring engine (pure functions, unit testable)
/internal/leaderboard— Redis sorted set ops
/internal/ws         — WebSocket hub + client management
/internal/push       — FCM notifications
/pkg/db              — PostgreSQL (sqlx or pgx), Redis client
/migrations          — SQL migration files

## Flutter Project Structure
lib/
  features/auth/       — Firebase Auth, onboarding flow
  features/groups/     — create/join/manage groups
  features/match/      — live score display, match status
  features/prediction/ — prediction cards, countdown timer, submission
  features/leaderboard/— live + final leaderboard
  core/websocket/      — WebSocket client, event handling
  core/api/            — HTTP client (Dio), models, repos

## API Endpoints (Go/Gin)
POST   /auth/verify          — validate Firebase token, return user
POST   /waitlist             — join waitlist
POST   /groups               — create group
POST   /groups/:id/join      — join via invite code
GET    /groups/:id/members   — member list
GET    /matches/:id          — match details
POST   /predictions          — submit prediction (server timestamps)
GET    /leaderboard/:group_id— current standings
WS     /ws/:match_id         — WebSocket connection

## Security / Validation
- All prediction submitted_at set server-side; client timestamp ignored
- Reject OVER predictions if over has already started (3s buffer)
- Predictions immutable post-submit (no UPDATE on predictions table)
- Rate limit: 10 req/s per user on prediction endpoint
- HTTPS everywhere; Firebase token required on all non-public endpoints

## Non-Functional
- WebSocket broadcast latency: <2s from CricAPI event
- Prediction ack: <500ms
- Concurrent users: 10k (Go goroutines handle this well natively)
- Load test to 20k before launch

## Delivery Order
W1: DB schema + migrations, Go server scaffold, Firebase auth, waitlist
W2: Groups + invites, Flutter auth + group UI, team total predictions
W3: CricAPI integration, over lifecycle engine, WebSocket hub, Flutter live UI
W4: Scoring engine, Redis leaderboard, push notifications, results screen
Mar 7: QA + load test
Mar 8: Launch

Start by outputting:
1. PostgreSQL migration files (full schema)
2. Go module structure (go.mod + directory scaffold)
3. WebSocket hub implementation in Go