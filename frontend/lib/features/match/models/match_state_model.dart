import 'package:freezed_annotation/freezed_annotation.dart';

part 'match_state_model.freezed.dart';
part 'match_state_model.g.dart';

@freezed
abstract class MatchStateModel with _$MatchStateModel {
  const factory MatchStateModel({
    @JsonKey(name: 'match_id') required String matchId,
    required String status,
    @JsonKey(name: 'current_over') required double currentOver,
    required String score,
    @JsonKey(name: 'last_over_runs') required int lastOverRuns,
  }) = _MatchStateModel;

  factory MatchStateModel.fromJson(Map<String, dynamic> json) =>
      _$MatchStateModelFromJson(json);
}
