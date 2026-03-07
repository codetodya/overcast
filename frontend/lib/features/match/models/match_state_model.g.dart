// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_state_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MatchStateModel _$MatchStateModelFromJson(Map<String, dynamic> json) =>
    _MatchStateModel(
      matchId: json['match_id'] as String,
      status: json['status'] as String,
      currentOver: (json['current_over'] as num).toDouble(),
      score: json['score'] as String,
      lastOverRuns: (json['last_over_runs'] as num).toInt(),
    );

Map<String, dynamic> _$MatchStateModelToJson(_MatchStateModel instance) =>
    <String, dynamic>{
      'match_id': instance.matchId,
      'status': instance.status,
      'current_over': instance.currentOver,
      'score': instance.score,
      'last_over_runs': instance.lastOverRuns,
    };
