import 'package:freezed_annotation/freezed_annotation.dart';

part 'prediction_model.freezed.dart';
part 'prediction_model.g.dart';

@freezed
abstract class PredictionModel with _$PredictionModel {
  const factory PredictionModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'group_id') required String groupId,
    @JsonKey(name: 'match_id') required String matchId,
    @JsonKey(name: 'prediction_type') required String predictionType,
    @JsonKey(name: 'over_number') int? overNumber,
    @JsonKey(name: 'predicted_value') required int predictedValue,
    @JsonKey(name: 'points_awarded') required int pointsAwarded,
    @JsonKey(name: 'submitted_at') required DateTime submittedAt,
  }) = _PredictionModel;

  factory PredictionModel.fromJson(Map<String, dynamic> json) =>
      _$PredictionModelFromJson(json);
}
