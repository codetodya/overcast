// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leaderboard_entry_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeaderboardEntryModel _$LeaderboardEntryModelFromJson(
  Map<String, dynamic> json,
) => _LeaderboardEntryModel(
  rank: (json['rank'] as num).toInt(),
  userId: json['user_id'] as String,
  displayName: json['display_name'] as String,
  avatarUrl: json['avatar_url'] as String?,
  totalPoints: (json['total_points'] as num).toDouble(),
);

Map<String, dynamic> _$LeaderboardEntryModelToJson(
  _LeaderboardEntryModel instance,
) => <String, dynamic>{
  'rank': instance.rank,
  'user_id': instance.userId,
  'display_name': instance.displayName,
  'avatar_url': instance.avatarUrl,
  'total_points': instance.totalPoints,
};
