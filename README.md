# OverCast Backend

Real-time cricket score prediction platform. Built for the ICC T20 World Cup Final 2026 (India vs New Zealand).

## Stack

- **Language:** Go 1.24
- **Router:** Gin
- **Database:** PostgreSQL 16 (pgx driver)
- **Cache:** Redis 7 (leaderboards)
- **WebSocket:** Gorilla WebSocket
- **Auth:** Firebase Admin SDK (JWT validation)
- **Push:** Firebase Cloud Messaging

## Quick Start

```bash
# Start Postgres + Redis
make up

# Run migrations
make migrate

# Start the server (default :8080)
make run
```

## Prerequisites

- Go 1.24+
- Docker & Docker Compose
- `psql` CLI (for migrations)
- Firebase service account credentials (set `GOOGLE_APPLICATION_CREDENTIALS`)

## Project Structure

```
cmd/server/              Server entrypoint
internal/
  auth/                  Firebase auth middleware, login, profile
  groups/                Group CRUD, invites, member management
  match/                 Match state, ingestion polling, over lifecycle
  prediction/            Submission handler, validation, immutability
  scoring/               Scoring engine (pure functions, no DB)
  leaderboard/           Redis sorted set operations
  ws/                    WebSocket hub + client management
  waitlist/              Email waitlist with referral system
  push/                  FCM push notifications
pkg/db/                  PostgreSQL and Redis connection setup
migrations/              SQL schema migrations (001–008)
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `PORT` | `8080` | Server listen port |
| `DATABASE_URL` | `postgres://overcast:overcast@localhost:5435/overcast?sslmode=disable` | PostgreSQL connection |
| `REDIS_URL` | `localhost:6380` | Redis address |
| `GOOGLE_APPLICATION_CREDENTIALS` | — | Path to Firebase service account JSON |

## Make Targets

| Command | Description |
|---------|-------------|
| `make up` | Start Postgres + Redis containers |
| `make down` | Stop containers |
| `make migrate` | Run all migrations on dev DB |
| `make migrate-test` | Run all migrations on test DB |
| `make test` | Run all Go tests |
| `make build` | Compile binary to `./server` |
| `make run` | Start dev server |

## Docker Compose Services

| Service | Port |
|---------|------|
| PostgreSQL (dev) | 5432 |
| PostgreSQL (test) | 5434 |
| Redis | 6380 |

## API Endpoints

### Public

| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/waitlist` | Join waitlist `{email, referred_by?}` |
| GET | `/api/waitlist?email=` | Check waitlist position |

### Auth (protected)

| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/auth/verify` | Validate Firebase token, upsert user |
| GET | `/api/users/me` | Get current user profile |
| PUT | `/api/users/me` | Update profile `{display_name?, avatar_url?, fcm_token?}` |

### Groups (protected)

| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/groups` | Create group `{name}` |
| GET | `/api/groups` | List user's groups |
| GET | `/api/groups/:groupId` | Get group details |
| POST | `/api/groups/:groupId/join` | Join with `{invite_code}` |
| DELETE | `/api/groups/:groupId/leave` | Leave group |
| GET | `/api/groups/:groupId/members` | List members |
| DELETE | `/api/groups/:groupId/members/:userId` | Remove member (host only) |

### Matches (protected)

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/matches` | List matches (optional `?status=`) |
| GET | `/api/matches/:matchId` | Get match details |

### Predictions (protected)

| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/predictions` | Submit prediction `{group_id, match_id, prediction_type, over_number?, predicted_value}` |
| GET | `/api/matches/:matchId/predictions` | Get user's predictions for a match |

### Leaderboard (protected)

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/leaderboard/:groupId` | Group leaderboard (optional `?match_id=`) |

### WebSocket

| Path | Description |
|------|-------------|
| `/api/ws/:matchId` | Live match updates. Auth via `?token=` or `Authorization` header |

WebSocket messages:
```json
{"match_id": "...", "status": "LIVE", "current_over": 5, "score": 42, "last_over_runs": 8}
```

## Scoring Rules

**Team Total:** exact = 25pts, ±5 = 15, ±10 = 10, ±20 = 5, else = 0

**Per Over:** exact = 10pts, ±1 = 6, ±3 = 3, ±5 = 1, else = 0

**Bonuses:**
- 3-over streak (each ±1): +5pts
- 5-over streak (each ±1): +15pts
- Submit within 15s of window opening: +1pt
- All 40 overs submitted: +10pts

## Testing

```bash
# Start test database
make up

# Run migrations on test DB
make migrate-test

# Run all tests
make test
```

## Seeded Match

The migration seeds one match for the MVP:

- **ID:** `WC2026-FINAL-001`
- **Teams:** India vs New Zealand
- **Format:** T20I, 20 overs/side
- **Start:** 2026-03-08 13:30:00 IST
- **Venue:** Narendra Modi Stadium
