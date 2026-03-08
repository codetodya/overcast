export interface User {
  id: string;
  firebase_uid: string;
  email: string;
  display_name: string;
  avatar_url: string;
  created_at: string;
}

export interface Group {
  id: string;
  name: string;
  invite_code: string;
  created_by: string;
  created_at: string;
}

export interface Member {
  user_id: string;
  display_name: string;
  avatar_url: string;
  role: string;
  joined_at: string;
}

export interface Match {
  id: string;
  team_a: string;
  team_b: string;
  venue: string;
  format: string;
  overs_per_side: number;
  start_time: string;
  status: string;
  current_over: number;
  current_score: string;
  created_at: string;
}

export interface OverResult {
  over: number;
  runs: number;
}

export interface MatchState {
  match_id: string;
  status: string;
  current_over: number;
  score: string;
  last_over_runs: number;
  over_history: OverResult[];
}

export interface TeamScore {
  runs: number;
  wickets: number;
}

export interface ScoreData {
  [team: string]: TeamScore;
}

export interface Prediction {
  id: string;
  user_id: string;
  group_id: string;
  match_id: string;
  prediction_type: string;
  over_number: number | null;
  predicted_value: number;
  actual_value: number | null;
  points_awarded: number;
  submitted_at: string;
}

export interface LeaderboardEntry {
  rank: number;
  user_id: string;
  display_name: string;
  avatar_url: string;
  total_points: number;
}

export interface WaitlistEntry {
  id: string;
  email: string;
  referral_code: string;
  position: number;
  signed_up_at: string;
}
