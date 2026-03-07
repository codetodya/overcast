// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MatchModel {

 String get id;@JsonKey(name: 'team_a') String get teamA;@JsonKey(name: 'team_b') String get teamB; String? get venue; String get format;@JsonKey(name: 'overs_per_side') int get oversPerSide;@JsonKey(name: 'start_time') DateTime get startTime; String get status;@JsonKey(name: 'current_over') double get currentOver;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of MatchModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchModelCopyWith<MatchModel> get copyWith => _$MatchModelCopyWithImpl<MatchModel>(this as MatchModel, _$identity);

  /// Serializes this MatchModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchModel&&(identical(other.id, id) || other.id == id)&&(identical(other.teamA, teamA) || other.teamA == teamA)&&(identical(other.teamB, teamB) || other.teamB == teamB)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.format, format) || other.format == format)&&(identical(other.oversPerSide, oversPerSide) || other.oversPerSide == oversPerSide)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.status, status) || other.status == status)&&(identical(other.currentOver, currentOver) || other.currentOver == currentOver)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,teamA,teamB,venue,format,oversPerSide,startTime,status,currentOver,createdAt);

@override
String toString() {
  return 'MatchModel(id: $id, teamA: $teamA, teamB: $teamB, venue: $venue, format: $format, oversPerSide: $oversPerSide, startTime: $startTime, status: $status, currentOver: $currentOver, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $MatchModelCopyWith<$Res>  {
  factory $MatchModelCopyWith(MatchModel value, $Res Function(MatchModel) _then) = _$MatchModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'team_a') String teamA,@JsonKey(name: 'team_b') String teamB, String? venue, String format,@JsonKey(name: 'overs_per_side') int oversPerSide,@JsonKey(name: 'start_time') DateTime startTime, String status,@JsonKey(name: 'current_over') double currentOver,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$MatchModelCopyWithImpl<$Res>
    implements $MatchModelCopyWith<$Res> {
  _$MatchModelCopyWithImpl(this._self, this._then);

  final MatchModel _self;
  final $Res Function(MatchModel) _then;

/// Create a copy of MatchModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? teamA = null,Object? teamB = null,Object? venue = freezed,Object? format = null,Object? oversPerSide = null,Object? startTime = null,Object? status = null,Object? currentOver = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,teamA: null == teamA ? _self.teamA : teamA // ignore: cast_nullable_to_non_nullable
as String,teamB: null == teamB ? _self.teamB : teamB // ignore: cast_nullable_to_non_nullable
as String,venue: freezed == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,oversPerSide: null == oversPerSide ? _self.oversPerSide : oversPerSide // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,currentOver: null == currentOver ? _self.currentOver : currentOver // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchModel].
extension MatchModelPatterns on MatchModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchModel value)  $default,){
final _that = this;
switch (_that) {
case _MatchModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchModel value)?  $default,){
final _that = this;
switch (_that) {
case _MatchModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'team_a')  String teamA, @JsonKey(name: 'team_b')  String teamB,  String? venue,  String format, @JsonKey(name: 'overs_per_side')  int oversPerSide, @JsonKey(name: 'start_time')  DateTime startTime,  String status, @JsonKey(name: 'current_over')  double currentOver, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchModel() when $default != null:
return $default(_that.id,_that.teamA,_that.teamB,_that.venue,_that.format,_that.oversPerSide,_that.startTime,_that.status,_that.currentOver,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'team_a')  String teamA, @JsonKey(name: 'team_b')  String teamB,  String? venue,  String format, @JsonKey(name: 'overs_per_side')  int oversPerSide, @JsonKey(name: 'start_time')  DateTime startTime,  String status, @JsonKey(name: 'current_over')  double currentOver, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _MatchModel():
return $default(_that.id,_that.teamA,_that.teamB,_that.venue,_that.format,_that.oversPerSide,_that.startTime,_that.status,_that.currentOver,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'team_a')  String teamA, @JsonKey(name: 'team_b')  String teamB,  String? venue,  String format, @JsonKey(name: 'overs_per_side')  int oversPerSide, @JsonKey(name: 'start_time')  DateTime startTime,  String status, @JsonKey(name: 'current_over')  double currentOver, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MatchModel() when $default != null:
return $default(_that.id,_that.teamA,_that.teamB,_that.venue,_that.format,_that.oversPerSide,_that.startTime,_that.status,_that.currentOver,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MatchModel implements MatchModel {
  const _MatchModel({required this.id, @JsonKey(name: 'team_a') required this.teamA, @JsonKey(name: 'team_b') required this.teamB, this.venue, required this.format, @JsonKey(name: 'overs_per_side') required this.oversPerSide, @JsonKey(name: 'start_time') required this.startTime, required this.status, @JsonKey(name: 'current_over') required this.currentOver, @JsonKey(name: 'created_at') required this.createdAt});
  factory _MatchModel.fromJson(Map<String, dynamic> json) => _$MatchModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'team_a') final  String teamA;
@override@JsonKey(name: 'team_b') final  String teamB;
@override final  String? venue;
@override final  String format;
@override@JsonKey(name: 'overs_per_side') final  int oversPerSide;
@override@JsonKey(name: 'start_time') final  DateTime startTime;
@override final  String status;
@override@JsonKey(name: 'current_over') final  double currentOver;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of MatchModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchModelCopyWith<_MatchModel> get copyWith => __$MatchModelCopyWithImpl<_MatchModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchModel&&(identical(other.id, id) || other.id == id)&&(identical(other.teamA, teamA) || other.teamA == teamA)&&(identical(other.teamB, teamB) || other.teamB == teamB)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.format, format) || other.format == format)&&(identical(other.oversPerSide, oversPerSide) || other.oversPerSide == oversPerSide)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.status, status) || other.status == status)&&(identical(other.currentOver, currentOver) || other.currentOver == currentOver)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,teamA,teamB,venue,format,oversPerSide,startTime,status,currentOver,createdAt);

@override
String toString() {
  return 'MatchModel(id: $id, teamA: $teamA, teamB: $teamB, venue: $venue, format: $format, oversPerSide: $oversPerSide, startTime: $startTime, status: $status, currentOver: $currentOver, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$MatchModelCopyWith<$Res> implements $MatchModelCopyWith<$Res> {
  factory _$MatchModelCopyWith(_MatchModel value, $Res Function(_MatchModel) _then) = __$MatchModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'team_a') String teamA,@JsonKey(name: 'team_b') String teamB, String? venue, String format,@JsonKey(name: 'overs_per_side') int oversPerSide,@JsonKey(name: 'start_time') DateTime startTime, String status,@JsonKey(name: 'current_over') double currentOver,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$MatchModelCopyWithImpl<$Res>
    implements _$MatchModelCopyWith<$Res> {
  __$MatchModelCopyWithImpl(this._self, this._then);

  final _MatchModel _self;
  final $Res Function(_MatchModel) _then;

/// Create a copy of MatchModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? teamA = null,Object? teamB = null,Object? venue = freezed,Object? format = null,Object? oversPerSide = null,Object? startTime = null,Object? status = null,Object? currentOver = null,Object? createdAt = null,}) {
  return _then(_MatchModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,teamA: null == teamA ? _self.teamA : teamA // ignore: cast_nullable_to_non_nullable
as String,teamB: null == teamB ? _self.teamB : teamB // ignore: cast_nullable_to_non_nullable
as String,venue: freezed == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,oversPerSide: null == oversPerSide ? _self.oversPerSide : oversPerSide // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,currentOver: null == currentOver ? _self.currentOver : currentOver // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
