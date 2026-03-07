// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MatchModel _$MatchModelFromJson(Map<String, dynamic> json) => _MatchModel(
  id: json['id'] as String,
  teamA: json['team_a'] as String,
  teamB: json['team_b'] as String,
  venue: json['venue'] as String?,
  format: json['format'] as String,
  oversPerSide: (json['overs_per_side'] as num).toInt(),
  startTime: DateTime.parse(json['start_time'] as String),
  status: json['status'] as String,
  currentOver: (json['current_over'] as num).toDouble(),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$MatchModelToJson(_MatchModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'team_a': instance.teamA,
      'team_b': instance.teamB,
      'venue': instance.venue,
      'format': instance.format,
      'overs_per_side': instance.oversPerSide,
      'start_time': instance.startTime.toIso8601String(),
      'status': instance.status,
      'current_over': instance.currentOver,
      'created_at': instance.createdAt.toIso8601String(),
    };
