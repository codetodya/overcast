// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prediction_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PredictionModel {

 String get id;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'group_id') String get groupId;@JsonKey(name: 'match_id') String get matchId;@JsonKey(name: 'prediction_type') String get predictionType;@JsonKey(name: 'over_number') int? get overNumber;@JsonKey(name: 'predicted_value') int get predictedValue;@JsonKey(name: 'points_awarded') int get pointsAwarded;@JsonKey(name: 'submitted_at') DateTime get submittedAt;
/// Create a copy of PredictionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PredictionModelCopyWith<PredictionModel> get copyWith => _$PredictionModelCopyWithImpl<PredictionModel>(this as PredictionModel, _$identity);

  /// Serializes this PredictionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PredictionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.predictionType, predictionType) || other.predictionType == predictionType)&&(identical(other.overNumber, overNumber) || other.overNumber == overNumber)&&(identical(other.predictedValue, predictedValue) || other.predictedValue == predictedValue)&&(identical(other.pointsAwarded, pointsAwarded) || other.pointsAwarded == pointsAwarded)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,groupId,matchId,predictionType,overNumber,predictedValue,pointsAwarded,submittedAt);

@override
String toString() {
  return 'PredictionModel(id: $id, userId: $userId, groupId: $groupId, matchId: $matchId, predictionType: $predictionType, overNumber: $overNumber, predictedValue: $predictedValue, pointsAwarded: $pointsAwarded, submittedAt: $submittedAt)';
}


}

/// @nodoc
abstract mixin class $PredictionModelCopyWith<$Res>  {
  factory $PredictionModelCopyWith(PredictionModel value, $Res Function(PredictionModel) _then) = _$PredictionModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'group_id') String groupId,@JsonKey(name: 'match_id') String matchId,@JsonKey(name: 'prediction_type') String predictionType,@JsonKey(name: 'over_number') int? overNumber,@JsonKey(name: 'predicted_value') int predictedValue,@JsonKey(name: 'points_awarded') int pointsAwarded,@JsonKey(name: 'submitted_at') DateTime submittedAt
});




}
/// @nodoc
class _$PredictionModelCopyWithImpl<$Res>
    implements $PredictionModelCopyWith<$Res> {
  _$PredictionModelCopyWithImpl(this._self, this._then);

  final PredictionModel _self;
  final $Res Function(PredictionModel) _then;

/// Create a copy of PredictionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? groupId = null,Object? matchId = null,Object? predictionType = null,Object? overNumber = freezed,Object? predictedValue = null,Object? pointsAwarded = null,Object? submittedAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,predictionType: null == predictionType ? _self.predictionType : predictionType // ignore: cast_nullable_to_non_nullable
as String,overNumber: freezed == overNumber ? _self.overNumber : overNumber // ignore: cast_nullable_to_non_nullable
as int?,predictedValue: null == predictedValue ? _self.predictedValue : predictedValue // ignore: cast_nullable_to_non_nullable
as int,pointsAwarded: null == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PredictionModel].
extension PredictionModelPatterns on PredictionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PredictionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PredictionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PredictionModel value)  $default,){
final _that = this;
switch (_that) {
case _PredictionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PredictionModel value)?  $default,){
final _that = this;
switch (_that) {
case _PredictionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'group_id')  String groupId, @JsonKey(name: 'match_id')  String matchId, @JsonKey(name: 'prediction_type')  String predictionType, @JsonKey(name: 'over_number')  int? overNumber, @JsonKey(name: 'predicted_value')  int predictedValue, @JsonKey(name: 'points_awarded')  int pointsAwarded, @JsonKey(name: 'submitted_at')  DateTime submittedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PredictionModel() when $default != null:
return $default(_that.id,_that.userId,_that.groupId,_that.matchId,_that.predictionType,_that.overNumber,_that.predictedValue,_that.pointsAwarded,_that.submittedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'group_id')  String groupId, @JsonKey(name: 'match_id')  String matchId, @JsonKey(name: 'prediction_type')  String predictionType, @JsonKey(name: 'over_number')  int? overNumber, @JsonKey(name: 'predicted_value')  int predictedValue, @JsonKey(name: 'points_awarded')  int pointsAwarded, @JsonKey(name: 'submitted_at')  DateTime submittedAt)  $default,) {final _that = this;
switch (_that) {
case _PredictionModel():
return $default(_that.id,_that.userId,_that.groupId,_that.matchId,_that.predictionType,_that.overNumber,_that.predictedValue,_that.pointsAwarded,_that.submittedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'group_id')  String groupId, @JsonKey(name: 'match_id')  String matchId, @JsonKey(name: 'prediction_type')  String predictionType, @JsonKey(name: 'over_number')  int? overNumber, @JsonKey(name: 'predicted_value')  int predictedValue, @JsonKey(name: 'points_awarded')  int pointsAwarded, @JsonKey(name: 'submitted_at')  DateTime submittedAt)?  $default,) {final _that = this;
switch (_that) {
case _PredictionModel() when $default != null:
return $default(_that.id,_that.userId,_that.groupId,_that.matchId,_that.predictionType,_that.overNumber,_that.predictedValue,_that.pointsAwarded,_that.submittedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PredictionModel implements PredictionModel {
  const _PredictionModel({required this.id, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'group_id') required this.groupId, @JsonKey(name: 'match_id') required this.matchId, @JsonKey(name: 'prediction_type') required this.predictionType, @JsonKey(name: 'over_number') this.overNumber, @JsonKey(name: 'predicted_value') required this.predictedValue, @JsonKey(name: 'points_awarded') required this.pointsAwarded, @JsonKey(name: 'submitted_at') required this.submittedAt});
  factory _PredictionModel.fromJson(Map<String, dynamic> json) => _$PredictionModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'group_id') final  String groupId;
@override@JsonKey(name: 'match_id') final  String matchId;
@override@JsonKey(name: 'prediction_type') final  String predictionType;
@override@JsonKey(name: 'over_number') final  int? overNumber;
@override@JsonKey(name: 'predicted_value') final  int predictedValue;
@override@JsonKey(name: 'points_awarded') final  int pointsAwarded;
@override@JsonKey(name: 'submitted_at') final  DateTime submittedAt;

/// Create a copy of PredictionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PredictionModelCopyWith<_PredictionModel> get copyWith => __$PredictionModelCopyWithImpl<_PredictionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PredictionModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PredictionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.predictionType, predictionType) || other.predictionType == predictionType)&&(identical(other.overNumber, overNumber) || other.overNumber == overNumber)&&(identical(other.predictedValue, predictedValue) || other.predictedValue == predictedValue)&&(identical(other.pointsAwarded, pointsAwarded) || other.pointsAwarded == pointsAwarded)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,groupId,matchId,predictionType,overNumber,predictedValue,pointsAwarded,submittedAt);

@override
String toString() {
  return 'PredictionModel(id: $id, userId: $userId, groupId: $groupId, matchId: $matchId, predictionType: $predictionType, overNumber: $overNumber, predictedValue: $predictedValue, pointsAwarded: $pointsAwarded, submittedAt: $submittedAt)';
}


}

/// @nodoc
abstract mixin class _$PredictionModelCopyWith<$Res> implements $PredictionModelCopyWith<$Res> {
  factory _$PredictionModelCopyWith(_PredictionModel value, $Res Function(_PredictionModel) _then) = __$PredictionModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'group_id') String groupId,@JsonKey(name: 'match_id') String matchId,@JsonKey(name: 'prediction_type') String predictionType,@JsonKey(name: 'over_number') int? overNumber,@JsonKey(name: 'predicted_value') int predictedValue,@JsonKey(name: 'points_awarded') int pointsAwarded,@JsonKey(name: 'submitted_at') DateTime submittedAt
});




}
/// @nodoc
class __$PredictionModelCopyWithImpl<$Res>
    implements _$PredictionModelCopyWith<$Res> {
  __$PredictionModelCopyWithImpl(this._self, this._then);

  final _PredictionModel _self;
  final $Res Function(_PredictionModel) _then;

/// Create a copy of PredictionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? groupId = null,Object? matchId = null,Object? predictionType = null,Object? overNumber = freezed,Object? predictedValue = null,Object? pointsAwarded = null,Object? submittedAt = null,}) {
  return _then(_PredictionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,predictionType: null == predictionType ? _self.predictionType : predictionType // ignore: cast_nullable_to_non_nullable
as String,overNumber: freezed == overNumber ? _self.overNumber : overNumber // ignore: cast_nullable_to_non_nullable
as int?,predictedValue: null == predictedValue ? _self.predictedValue : predictedValue // ignore: cast_nullable_to_non_nullable
as int,pointsAwarded: null == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
