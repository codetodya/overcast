package scoring

import "time"

// ScoreTeamTotal calculates points for a team total prediction.
// exact=25, ±5=15, ±10=10, ±20=5, else=0
func ScoreTeamTotal(predicted, actual int) int {
	diff := abs(predicted - actual)
	switch {
	case diff == 0:
		return 25
	case diff <= 5:
		return 15
	case diff <= 10:
		return 10
	case diff <= 20:
		return 5
	default:
		return 0
	}
}

// ScoreOver calculates points for a per-over prediction.
// exact=10, ±1=6, ±3=3, ±5=1, else=0
func ScoreOver(predicted, actual int) int {
	diff := abs(predicted - actual)
	switch {
	case diff == 0:
		return 10
	case diff <= 1:
		return 6
	case diff <= 3:
		return 3
	case diff <= 5:
		return 1
	default:
		return 0
	}
}

// CalcStreakBonus calculates bonus points for consecutive accurate over predictions.
// Each element is the absolute diff for that over.
// 3-over streak (all ±1) = +5pts, 5-over streak (all ±1) = +15pts
func CalcStreakBonus(diffs []int) int {
	bonus := 0
	streak := 0
	for _, d := range diffs {
		if d <= 1 {
			streak++
			if streak == 5 {
				bonus += 15
				streak = 0
			} else if streak == 3 {
				bonus += 5
			}
		} else {
			streak = 0
		}
	}
	return bonus
}

// CalcEarlySubmitBonus returns +1 if submitted within 15s of window opening.
func CalcEarlySubmitBonus(submittedAt, windowOpenedAt time.Time) int {
	if submittedAt.Sub(windowOpenedAt) <= 15*time.Second {
		return 1
	}
	return 0
}

// CalcAllOversBonus returns +10 if the user submitted predictions for all overs.
func CalcAllOversBonus(submittedCount, totalOvers int) int {
	if submittedCount >= totalOvers {
		return 10
	}
	return 0
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}
