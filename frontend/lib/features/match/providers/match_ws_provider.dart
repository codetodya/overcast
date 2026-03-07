import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/websocket/ws_client.dart';
import 'package:overcast/features/match/models/match_state_model.dart';

final matchWsProvider = StreamProvider.autoDispose
    .family<MatchStateModel, String>((ref, matchId) {
  final client = WsClient(matchId);
  ref.onDispose(client.dispose);
  return client.stream;
});

final selectedGroupProvider = StateProvider<String?>((ref) => null);
