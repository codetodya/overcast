import type {
  User,
  Group,
  Member,
  Match,
  Prediction,
  LeaderboardEntry,
  WaitlistEntry,
} from "./types";
import { getIdToken } from "./firebase";

async function apiFetch<T>(
  path: string,
  options: RequestInit = {}
): Promise<T> {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...((options.headers as Record<string, string>) || {}),
  };

  const token = await getIdToken();
  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  }

  const res = await fetch(path, { ...options, headers });

  if (!res.ok) {
    const body = await res.text();
    throw new Error(`API error ${res.status}: ${body}`);
  }

  return res.json() as Promise<T>;
}

// --- Auth ---

export function verifyAuth(idToken: string) {
  return apiFetch<{ user: User; token: string }>("/api/auth/verify", {
    method: "POST",
    body: JSON.stringify({ id_token: idToken }),
  });
}

export function getMe() {
  return apiFetch<{ user: User }>("/api/users/me").then((r) => r.user);
}

export function updateMe(data: Partial<Pick<User, "display_name" | "avatar_url">>) {
  return apiFetch<{ user: User }>("/api/users/me", {
    method: "PUT",
    body: JSON.stringify(data),
  }).then((r) => r.user);
}

// --- Waitlist ---

export function joinWaitlist(email: string, referralCode?: string) {
  return apiFetch<{ waitlist: WaitlistEntry }>("/api/waitlist", {
    method: "POST",
    body: JSON.stringify({ email, referral_code: referralCode }),
  }).then((r) => r.waitlist);
}

export function getWaitlistStatus(email: string) {
  return apiFetch<{ waitlist: WaitlistEntry }>(
    `/api/waitlist?email=${encodeURIComponent(email)}`
  ).then((r) => r.waitlist);
}

// --- Groups ---

export function createGroup(name: string) {
  return apiFetch<{ group: Group }>("/api/groups", {
    method: "POST",
    body: JSON.stringify({ name }),
  }).then((r) => r.group);
}

export function listGroups() {
  return apiFetch<{ groups: Group[] }>("/api/groups").then((r) => r.groups);
}

export function getGroup(groupId: string) {
  return apiFetch<{ group: Group }>(`/api/groups/${groupId}`).then((r) => r.group);
}

export function joinGroup(groupId: string, inviteCode: string) {
  return apiFetch<{ message: string }>(`/api/groups/${groupId}/join`, {
    method: "POST",
    body: JSON.stringify({ invite_code: inviteCode }),
  });
}

export function leaveGroup(groupId: string) {
  return apiFetch<{ message: string }>(`/api/groups/${groupId}/leave`, {
    method: "DELETE",
  });
}

export function getGroupMembers(groupId: string) {
  return apiFetch<{ members: Member[] }>(`/api/groups/${groupId}/members`).then(
    (r) => r.members
  );
}

export function removeGroupMember(groupId: string, userId: string) {
  return apiFetch<{ message: string }>(
    `/api/groups/${groupId}/members/${userId}`,
    { method: "DELETE" }
  );
}

// --- Matches ---

export function listMatches() {
  return apiFetch<{ matches: Match[] }>("/api/matches").then((r) => r.matches);
}

export function getMatch(matchId: string) {
  return apiFetch<{ match: Match }>(`/api/matches/${matchId}`).then((r) => r.match);
}

// --- Predictions ---

export function submitPrediction(data: {
  group_id: string;
  match_id: string;
  prediction_type: string;
  over_number?: number;
  predicted_value: number;
}) {
  return apiFetch<{ prediction: Prediction }>("/api/predictions", {
    method: "POST",
    body: JSON.stringify(data),
  }).then((r) => r.prediction);
}

export function getMatchPredictions(matchId: string) {
  return apiFetch<{ predictions: Prediction[] }>(
    `/api/matches/${matchId}/predictions`
  ).then((r) => r.predictions);
}

// --- Leaderboard ---

export function getLeaderboard(groupId: string, matchId?: string) {
  const params = matchId
    ? `?match_id=${encodeURIComponent(matchId)}`
    : "";
  return apiFetch<{ leaderboard: LeaderboardEntry[] }>(
    `/api/leaderboard/${groupId}${params}`
  ).then((r) => r.leaderboard);
}
