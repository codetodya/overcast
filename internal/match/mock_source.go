package match

import "context"

// MockSource is a mock implementation of MatchDataSource for testing and MVP.
type MockSource struct {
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
	state, ok := m.States[matchID]
	if !ok {
		return &MatchState{
			MatchID: matchID,
			Status:  "scheduled",
		}, nil
	}
	return state, nil
}
