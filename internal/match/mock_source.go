package match

import (
	"context"
	"sync"
)

// MockSource is a mock implementation of MatchDataSource for testing and MVP.
type MockSource struct {
	mu     sync.RWMutex
	States map[string]*MatchState
}

// NewMockSource creates a MockSource with default state.
func NewMockSource() *MockSource {
	return &MockSource{
		States: map[string]*MatchState{
			"WC2026-FINAL-001": {
				MatchID:      "WC2026-FINAL-001",
				Status:       "scheduled",
				CurrentOver:  0,
				Score:        "{}",
				LastOverRuns: 0,
			},
		},
	}
}

// FetchState returns the mock state for a match.
func (m *MockSource) FetchState(ctx context.Context, matchID string) (*MatchState, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	state, ok := m.States[matchID]
	if !ok {
		return &MatchState{
			MatchID: matchID,
			Status:  "scheduled",
		}, nil
	}

	// Return a copy to avoid data races after releasing the lock.
	cp := *state
	return &cp, nil
}
