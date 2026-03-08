"use client";

import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import AuthGuard from "@/components/ui/auth-guard";
import { getMatch, getMatchPredictions, listGroups, submitPrediction } from "@/lib/api";
import { useMatchWebSocket } from "@/lib/use-websocket";
import type { Match, Prediction, Group, ScoreData } from "@/lib/types";
import LeaderboardMini from "@/components/leaderboard/leaderboard-mini";

function MatchDetailContent() {
  const { matchId } = useParams<{ matchId: string }>();
  const [match, setMatch] = useState<Match | null>(null);
  const [predictions, setPredictions] = useState<Prediction[]>([]);
  const [groups, setGroups] = useState<Group[]>([]);
  const [selectedGroup, setSelectedGroup] = useState("");
  const [loading, setLoading] = useState(true);
  const { matchState, connected } = useMatchWebSocket(matchId);

  const [teamAScore, setTeamAScore] = useState("");
  const [teamBScore, setTeamBScore] = useState("");
  const [overRuns, setOverRuns] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [submitMsg, setSubmitMsg] = useState("");

  useEffect(() => {
    Promise.all([getMatch(matchId), getMatchPredictions(matchId), listGroups()])
      .then(([m, p, g]) => {
        setMatch(m);
        setPredictions(p);
        setGroups(g);
        if (g.length > 0) setSelectedGroup(g[0].id);
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  }, [matchId]);

  // Re-fetch predictions when the over advances (scoring may have updated points)
  useEffect(() => {
    if (!matchState?.current_over) return;
    getMatchPredictions(matchId)
      .then(setPredictions)
      .catch(() => {});
  }, [matchState?.current_over, matchId]);

  async function handleTeamTotal(e: React.FormEvent) {
    e.preventDefault();
    if (!selectedGroup || !match) return;
    setSubmitting(true);
    setSubmitMsg("");
    try {
      const promises = [];
      if (teamAScore) {
        promises.push(
          submitPrediction({
            group_id: selectedGroup,
            match_id: matchId,
            prediction_type: "TEAM_TOTAL",
            over_number: 1,
            predicted_value: parseInt(teamAScore),
          })
        );
      }
      if (teamBScore) {
        promises.push(
          submitPrediction({
            group_id: selectedGroup,
            match_id: matchId,
            prediction_type: "TEAM_TOTAL",
            over_number: 2,
            predicted_value: parseInt(teamBScore),
          })
        );
      }
      await Promise.all(promises);
      setSubmitMsg("Team total predictions submitted!");
      const updated = await getMatchPredictions(matchId);
      setPredictions(updated);
    } catch (err) {
      setSubmitMsg(err instanceof Error ? err.message : "Failed to submit");
    } finally {
      setSubmitting(false);
    }
  }

  async function handleOverPrediction(e: React.FormEvent) {
    e.preventDefault();
    if (!selectedGroup || !matchState) return;
    setSubmitting(true);
    setSubmitMsg("");
    try {
      await submitPrediction({
        group_id: selectedGroup,
        match_id: matchId,
        prediction_type: "OVER",
        over_number: nextOverNumber,
        predicted_value: parseInt(overRuns),
      });
      setSubmitMsg("Over prediction submitted!");
      setOverRuns("");
      const updated = await getMatchPredictions(matchId);
      setPredictions(updated);
    } catch (err) {
      setSubmitMsg(err instanceof Error ? err.message : "Failed to submit");
    } finally {
      setSubmitting(false);
    }
  }

  if (loading) {
    return <p className="text-gray-400">Loading match...</p>;
  }

  if (!match) {
    return <p className="text-red-400">Match not found</p>;
  }

  const currentStatus = (matchState?.status || match.status).toUpperCase();
  const currentOver = matchState?.current_over ?? match.current_over;
  const scoreRaw = matchState?.score ?? match.current_score ?? "{}";
  const overHistory = matchState?.over_history ?? [];

  let scoreData: ScoreData = {};
  try {
    const parsed = typeof scoreRaw === "string" ? JSON.parse(scoreRaw) : scoreRaw;
    if (parsed && typeof parsed === "object") {
      scoreData = parsed as ScoreData;
    }
  } catch {
    // ignore malformed score JSON
  }

  const nextOverNumber = (currentOver || 0) + 2;
  const nextOverAlreadyPredicted = predictions.some(
    (p) => p.prediction_type === "OVER" && p.over_number === nextOverNumber
  );

  const teamATotalPred = predictions.find(
    (p) => p.prediction_type === "TEAM_TOTAL" && p.over_number === 1
  );
  const teamBTotalPred = predictions.find(
    (p) => p.prediction_type === "TEAM_TOTAL" && p.over_number === 2
  );

  return (
    <div className="space-y-6">
      <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
        <div className="mb-4 flex items-center justify-between">
          <h1 className="text-2xl font-bold">
            {match.team_a} vs {match.team_b}
          </h1>
          <div className="flex items-center gap-2">
            {connected && (
              <span className="h-2 w-2 rounded-full bg-green-500" title="Live connected" />
            )}
            <span
              className={`rounded-full px-3 py-1 text-xs font-medium ${
                currentStatus === "LIVE"
                  ? "bg-red-500/20 text-red-400"
                  : "bg-blue-500/20 text-blue-400"
              }`}
            >
              {currentStatus}
            </span>
          </div>
        </div>
        <div className="flex gap-6 text-sm text-gray-400">
          <span>{match.venue}</span>
          <span>{match.format} - {match.overs_per_side} overs</span>
        </div>
        {currentStatus === "LIVE" && (
          <div className="mt-4 flex gap-8">
            {Object.entries(scoreData).map(([team, data]) => (
              <div key={team}>
                <span className="text-sm text-gray-400 capitalize">{team}</span>
                <p className="text-3xl font-bold text-emerald-400">
                  {data.runs}/{data.wickets}
                </p>
              </div>
            ))}
            <div>
              <span className="text-sm text-gray-400">Over</span>
              <p className="text-3xl font-bold">{currentOver}</p>
            </div>
            {matchState?.last_over_runs != null && (
              <div>
                <span className="text-sm text-gray-400">Last Over</span>
                <p className="text-3xl font-bold">{matchState.last_over_runs}</p>
              </div>
            )}
          </div>
        )}
      </div>

      {overHistory.length > 0 && (
        <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
          <h2 className="mb-3 text-lg font-semibold">Over-by-Over</h2>
          <div className="flex gap-2 overflow-x-auto pb-2">
            {overHistory.map((o) => (
              <div
                key={o.over}
                className="flex min-w-[56px] flex-col items-center rounded-lg bg-gray-800 px-3 py-2"
              >
                <span className="text-xs text-gray-400">Ov {o.over}</span>
                <span className="text-lg font-bold text-emerald-400">{o.runs}</span>
              </div>
            ))}
          </div>
        </div>
      )}

      {groups.length > 0 && (
        <div className="flex items-center gap-3">
          <label className="text-sm text-gray-400">Group:</label>
          <select
            value={selectedGroup}
            onChange={(e) => setSelectedGroup(e.target.value)}
            className="rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm focus:border-emerald-500 focus:outline-none"
          >
            {groups.map((g) => (
              <option key={g.id} value={g.id}>{g.name}</option>
            ))}
          </select>
        </div>
      )}

      {groups.length === 0 && (
        <div className="rounded-lg border border-yellow-700 bg-yellow-900/20 px-4 py-3 text-sm text-yellow-400">
          <a href="/groups" className="underline">Join or create a group</a> to make predictions.
        </div>
      )}

      {submitMsg && (
        <div className={`rounded-lg px-4 py-2 text-sm ${submitMsg.includes("error") || submitMsg.includes("Failed") ? "bg-red-900/30 text-red-400" : "bg-emerald-900/30 text-emerald-400"}`}>
          {submitMsg}
        </div>
      )}

      {(currentStatus === "SCHEDULED" || currentStatus === "TOSS") && selectedGroup && (
        <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
          <h2 className="mb-4 text-lg font-semibold">Team Total Predictions</h2>
          <form onSubmit={handleTeamTotal} className="flex flex-wrap items-end gap-4">
            <label className="block">
              <span className="mb-1 block text-sm text-gray-400">
                {match.team_a} Total
                {teamATotalPred && (
                  <span className="ml-2 text-emerald-400">
                    (submitted: {teamATotalPred.predicted_value})
                  </span>
                )}
              </span>
              <input
                type="number"
                min="0"
                max="400"
                value={teamAScore}
                onChange={(e) => setTeamAScore(e.target.value)}
                disabled={!!teamATotalPred}
                placeholder={teamATotalPred ? String(teamATotalPred.predicted_value) : ""}
                className="w-28 rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm focus:border-emerald-500 focus:outline-none disabled:opacity-50"
              />
            </label>
            <label className="block">
              <span className="mb-1 block text-sm text-gray-400">
                {match.team_b} Total
                {teamBTotalPred && (
                  <span className="ml-2 text-emerald-400">
                    (submitted: {teamBTotalPred.predicted_value})
                  </span>
                )}
              </span>
              <input
                type="number"
                min="0"
                max="400"
                value={teamBScore}
                onChange={(e) => setTeamBScore(e.target.value)}
                disabled={!!teamBTotalPred}
                placeholder={teamBTotalPred ? String(teamBTotalPred.predicted_value) : ""}
                className="w-28 rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm focus:border-emerald-500 focus:outline-none disabled:opacity-50"
              />
            </label>
            {(!teamATotalPred || !teamBTotalPred) && (
              <button
                type="submit"
                disabled={submitting || (!teamAScore && !teamBScore)}
                className="rounded-lg bg-emerald-600 px-4 py-2 text-sm font-semibold transition hover:bg-emerald-500 disabled:opacity-50"
              >
                Submit
              </button>
            )}
          </form>
        </div>
      )}

      {currentStatus === "LIVE" && selectedGroup && (
        <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
          <h2 className="mb-4 text-lg font-semibold">
            Over {nextOverNumber} Prediction
          </h2>
          {nextOverAlreadyPredicted ? (
            <p className="text-sm text-gray-400">
              You already submitted a prediction for Over {nextOverNumber}.
              Waiting for the next over...
            </p>
          ) : (
            <form onSubmit={handleOverPrediction} className="flex items-end gap-4">
              <label className="block">
                <span className="mb-1 block text-sm text-gray-400">Predicted Runs (0-36)</span>
                <input
                  type="number"
                  min="0"
                  max="36"
                  value={overRuns}
                  onChange={(e) => setOverRuns(e.target.value)}
                  required
                  className="w-28 rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm focus:border-emerald-500 focus:outline-none"
                />
              </label>
              <button
                type="submit"
                disabled={submitting}
                className="rounded-lg bg-emerald-600 px-4 py-2 text-sm font-semibold transition hover:bg-emerald-500 disabled:opacity-50"
              >
                Submit
              </button>
            </form>
          )}
        </div>
      )}

      {predictions.length > 0 && (
        <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
          <h2 className="mb-4 text-lg font-semibold">Your Predictions</h2>
          <div className="space-y-2">
            {predictions.map((p) => (
              <div
                key={p.id}
                className="flex items-center justify-between rounded-lg bg-gray-800 px-4 py-3"
              >
                <div className="flex flex-col gap-0.5">
                  <span className="text-sm font-medium">
                    {p.prediction_type === "TEAM_TOTAL"
                      ? `${p.over_number === 1 ? match.team_a : match.team_b} Total`
                      : `Over ${p.over_number}`}
                  </span>
                  <div className="flex gap-3 text-sm text-gray-400">
                    <span>Predicted: <span className="text-white">{p.predicted_value}</span></span>
                    {p.actual_value != null && (
                      <span>Actual: <span className="text-white">{p.actual_value}</span></span>
                    )}
                  </div>
                </div>
                <span className={`text-sm font-semibold ${p.actual_value != null ? (p.points_awarded > 0 ? "text-emerald-400" : "text-red-400") : "text-gray-500"}`}>
                  {p.actual_value != null ? `${p.points_awarded} pts` : "Pending"}
                </span>
              </div>
            ))}
          </div>
        </div>
      )}

      {selectedGroup && (
        <LeaderboardMini groupId={selectedGroup} matchId={matchId} />
      )}
    </div>
  );
}

export default function MatchDetail() {
  return (
    <AuthGuard>
      <MatchDetailContent />
    </AuthGuard>
  );
}
