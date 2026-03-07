// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_state_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MatchStateModel {

@JsonKey(name: 'match_id') String get matchId; String get status;@JsonKey(name: 'current_over') double get currentOver; String get score;@JsonKey(name: 'last_over_runs') int get lastOverRuns;
/// Create a copy of MatchStateModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchStateModelCopyWith<MatchStateModel> get copyWith => _$MatchStateModelCopyWithImpl<MatchStateModel>(this as MatchStateModel, _$identity);

  /// Serializes this MatchStateModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchStateModel&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.status, status) || other.status == status)&&(identical(other.currentOver, currentOver) || other.currentOver == currentOver)&&(identical(other.score, score) || other.score == score)&&(identical(other.lastOverRuns, lastOverRuns) || other.lastOverRuns == lastOverRuns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,status,currentOver,score,lastOverRuns);

@override
String toString() {
  return 'MatchStateModel(matchId: $matchId, status: $status, currentOver: $currentOver, score: $score, lastOverRuns: $lastOverRuns)';
}


}

/// @nodoc
abstract mixin class $MatchStateModelCopyWith<$Res>  {
  factory $MatchStateModelCopyWith(MatchStateModel value, $Res Function(MatchStateModel) _then) = _$MatchStateModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'match_id') String matchId, String status,@JsonKey(name: 'current_over') double currentOver, String score,@JsonKey(name: 'last_over_runs') int lastOverRuns
});




}
/// @nodoc
class _$MatchStateModelCopyWithImpl<$Res>
    implements $MatchStateModelCopyWith<$Res> {
  _$MatchStateModelCopyWithImpl(this._self, this._then);

  final MatchStateModel _self;
  final $Res Function(MatchStateModel) _then;

/// Create a copy of MatchStateModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matchId = null,Object? status = null,Object? currentOver = null,Object? score = null,Object? lastOverRuns = null,}) {
  return _then(_self.copyWith(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,currentOver: null == currentOver ? _self.currentOver : currentOver // ignore: cast_nullable_to_non_nullable
as double,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String,lastOverRuns: null == lastOverRuns ? _self.lastOverRuns : lastOverRuns // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchStateModel].
extension MatchStateModelPatterns on MatchStateModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchStateModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchStateModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchStateModel value)  $default,){
final _that = this;
switch (_that) {
case _MatchStateModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchStateModel value)?  $default,){
final _that = this;
switch (_that) {
case _MatchStateModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'match_id')  String matchId,  String status, @JsonKey(name: 'current_over')  double currentOver,  String score, @JsonKey(name: 'last_over_runs')  int lastOverRuns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchStateModel() when $default != null:
return $default(_that.matchId,_that.status,_that.currentOver,_that.score,_that.lastOverRuns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'match_id')  String matchId,  String status, @JsonKey(name: 'current_over')  double currentOver,  String score, @JsonKey(name: 'last_over_runs')  int lastOverRuns)  $default,) {final _that = this;
switch (_that) {
case _MatchStateModel():
return $default(_that.matchId,_that.status,_that.currentOver,_that.score,_that.lastOverRuns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'match_id')  String matchId,  String status, @JsonKey(name: 'current_over')  double currentOver,  String score, @JsonKey(name: 'last_over_runs')  int lastOverRuns)?  $default,) {final _that = this;
switch (_that) {
case _MatchStateModel() when $default != null:
return $default(_that.matchId,_that.status,_that.currentOver,_that.score,_that.lastOverRuns);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MatchStateModel implements MatchStateModel {
  const _MatchStateModel({@JsonKey(name: 'match_id') required this.matchId, required this.status, @JsonKey(name: 'current_over') required this.currentOver, required this.score, @JsonKey(name: 'last_over_runs') required this.lastOverRuns});
  factory _MatchStateModel.fromJson(Map<String, dynamic> json) => _$MatchStateModelFromJson(json);

@override@JsonKey(name: 'match_id') final  String matchId;
@override final  String status;
@override@JsonKey(name: 'current_over') final  double currentOver;
@override final  String score;
@override@JsonKey(name: 'last_over_runs') final  int lastOverRuns;

/// Create a copy of MatchStateModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchStateModelCopyWith<_MatchStateModel> get copyWith => __$MatchStateModelCopyWithImpl<_MatchStateModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchStateModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchStateModel&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.status, status) || other.status == status)&&(identical(other.currentOver, currentOver) || other.currentOver == currentOver)&&(identical(other.score, score) || other.score == score)&&(identical(other.lastOverRuns, lastOverRuns) || other.lastOverRuns == lastOverRuns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,status,currentOver,score,lastOverRuns);

@override
String toString() {
  return 'MatchStateModel(matchId: $matchId, status: $status, currentOver: $currentOver, score: $score, lastOverRuns: $lastOverRuns)';
}


}

/// @nodoc
abstract mixin class _$MatchStateModelCopyWith<$Res> implements $MatchStateModelCopyWith<$Res> {
  factory _$MatchStateModelCopyWith(_MatchStateModel value, $Res Function(_MatchStateModel) _then) = __$MatchStateModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'match_id') String matchId, String status,@JsonKey(name: 'current_over') double currentOver, String score,@JsonKey(name: 'last_over_runs') int lastOverRuns
});




}
/// @nodoc
class __$MatchStateModelCopyWithImpl<$Res>
    implements _$MatchStateModelCopyWith<$Res> {
  __$MatchStateModelCopyWithImpl(this._self, this._then);

  final _MatchStateModel _self;
  final $Res Function(_MatchStateModel) _then;

/// Create a copy of MatchStateModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? status = null,Object? currentOver = null,Object? score = null,Object? lastOverRuns = null,}) {
  return _then(_MatchStateModel(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,currentOver: null == currentOver ? _self.currentOver : currentOver // ignore: cast_nullable_to_non_nullable
as double,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String,lastOverRuns: null == lastOverRuns ? _self.lastOverRuns : lastOverRuns // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
