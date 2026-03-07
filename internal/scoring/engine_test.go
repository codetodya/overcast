package scoring

import (
	"testing"
	"time"
)

func TestScoreTeamTotal(t *testing.T) {
	tests := []struct {
		name      string
		predicted int
		actual    int
		want      int
	}{
		{"exact", 150, 150, 25},
		{"off by 1", 151, 150, 15},
		{"off by 5", 155, 150, 15},
		{"off by 6", 156, 150, 10},
		{"off by 10", 160, 150, 10},
		{"off by 11", 161, 150, 5},
		{"off by 20", 170, 150, 5},
		{"off by 21", 171, 150, 0},
		{"off by 50", 200, 150, 0},
		{"negative diff", 140, 150, 10},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := ScoreTeamTotal(tt.predicted, tt.actual)
			if got != tt.want {
				t.Errorf("ScoreTeamTotal(%d, %d) = %d, want %d", tt.predicted, tt.actual, got, tt.want)
			}
		})
	}
}

func TestScoreOver(t *testing.T) {
	tests := []struct {
		name      string
		predicted int
		actual    int
		want      int
	}{
		{"exact", 6, 6, 10},
		{"off by 1", 7, 6, 6},
		{"off by 2", 8, 6, 3},
		{"off by 3", 9, 6, 3},
		{"off by 4", 10, 6, 1},
		{"off by 5", 11, 6, 1},
		{"off by 6", 12, 6, 0},
		{"off by 10", 16, 6, 0},
		{"negative diff", 4, 6, 3},
		{"zero predicted", 0, 0, 10},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := ScoreOver(tt.predicted, tt.actual)
			if got != tt.want {
				t.Errorf("ScoreOver(%d, %d) = %d, want %d", tt.predicted, tt.actual, got, tt.want)
			}
		})
	}
}

func TestCalcStreakBonus(t *testing.T) {
	tests := []struct {
		name  string
		diffs []int
		want  int
	}{
		{"no streak", []int{2, 3, 4}, 0},
		{"3-over streak", []int{0, 1, 0}, 5},
		{"5-over streak", []int{0, 1, 0, 1, 0}, 20},
		{"broken streak", []int{0, 1, 2, 0, 1}, 0},
		{"two 3-streaks", []int{0, 1, 0, 2, 1, 0, 1}, 10},
		{"empty", []int{}, 0},
		{"single", []int{0}, 0},
		{"all exact 6", []int{0, 0, 0, 0, 0, 0}, 20},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := CalcStreakBonus(tt.diffs)
			if got != tt.want {
				t.Errorf("CalcStreakBonus(%v) = %d, want %d", tt.diffs, got, tt.want)
			}
		})
	}
}

func TestCalcEarlySubmitBonus(t *testing.T) {
	base := time.Now()
	tests := []struct {
		name        string
		submittedAt time.Time
		windowOpen  time.Time
		want        int
	}{
		{"within 15s", base.Add(10 * time.Second), base, 1},
		{"exactly 15s", base.Add(15 * time.Second), base, 1},
		{"after 15s", base.Add(16 * time.Second), base, 0},
		{"immediate", base, base, 1},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := CalcEarlySubmitBonus(tt.submittedAt, tt.windowOpen)
			if got != tt.want {
				t.Errorf("CalcEarlySubmitBonus() = %d, want %d", got, tt.want)
			}
		})
	}
}

func TestCalcAllOversBonus(t *testing.T) {
	tests := []struct {
		name      string
		submitted int
		total     int
		want      int
	}{
		{"all submitted", 40, 40, 10},
		{"more than total", 42, 40, 10},
		{"missing one", 39, 40, 0},
		{"none submitted", 0, 40, 0},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := CalcAllOversBonus(tt.submitted, tt.total)
			if got != tt.want {
				t.Errorf("CalcAllOversBonus(%d, %d) = %d, want %d", tt.submitted, tt.total, got, tt.want)
			}
		})
	}
}
