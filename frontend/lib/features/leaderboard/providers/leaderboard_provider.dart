import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/constants.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/repositories/leaderboard_repository.dart';

final leaderboardProvider = FutureProvider.autoDispose
    .family<List<LeaderboardEntryModel>, String>((ref, groupId) async {
  final repo = ref.watch(leaderboardRepositoryProvider);
  return repo.getLeaderboard(groupId, matchId: kSeededMatchId);
});
