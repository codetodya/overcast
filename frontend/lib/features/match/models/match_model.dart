import 'package:freezed_annotation/freezed_annotation.dart';

part 'match_model.freezed.dart';
part 'match_model.g.dart';

@freezed
abstract class MatchModel with _$MatchModel {
  const factory MatchModel({
    required String id,
    @JsonKey(name: 'team_a') required String teamA,
    @JsonKey(name: 'team_b') required String teamB,
    String? venue,
    required String format,
    @JsonKey(name: 'overs_per_side') required int oversPerSide,
    @JsonKey(name: 'start_time') required DateTime startTime,
    required String status,
    @JsonKey(name: 'current_over') required double currentOver,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _MatchModel;

  factory MatchModel.fromJson(Map<String, dynamic> json) =>
      _$MatchModelFromJson(json);
}
