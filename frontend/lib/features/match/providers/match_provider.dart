import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/match/models/match_model.dart';
import 'package:overcast/features/match/repositories/match_repository.dart';

final matchesListProvider = FutureProvider<List<MatchModel>>((ref) async {
  final repo = ref.watch(matchRepositoryProvider);
  return repo.getMatches();
});

final matchDetailProvider =
    FutureProvider.family<MatchModel, String>((ref, matchId) async {
  final repo = ref.watch(matchRepositoryProvider);
  return repo.getMatch(matchId);
});
