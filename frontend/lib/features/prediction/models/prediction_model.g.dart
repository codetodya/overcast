// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prediction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PredictionModel _$PredictionModelFromJson(Map<String, dynamic> json) =>
    _PredictionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      groupId: json['group_id'] as String,
      matchId: json['match_id'] as String,
      predictionType: json['prediction_type'] as String,
      overNumber: (json['over_number'] as num?)?.toInt(),
      predictedValue: (json['predicted_value'] as num).toInt(),
      pointsAwarded: (json['points_awarded'] as num).toInt(),
      submittedAt: DateTime.parse(json['submitted_at'] as String),
    );

Map<String, dynamic> _$PredictionModelToJson(_PredictionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'group_id': instance.groupId,
      'match_id': instance.matchId,
      'prediction_type': instance.predictionType,
      'over_number': instance.overNumber,
      'predicted_value': instance.predictedValue,
      'points_awarded': instance.pointsAwarded,
      'submitted_at': instance.submittedAt.toIso8601String(),
    };
