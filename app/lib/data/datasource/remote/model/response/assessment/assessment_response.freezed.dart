// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assessment_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssessmentResponse {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'patientId') String get patientId;@JsonKey(name: 'userId') String get userId;@JsonKey(name: 'patientName') String? get patientName;@JsonKey(name: 'visitType') String get visitType;@JsonKey(name: 'visitDate') String? get visitDate;@JsonKey(name: 'bsaTotal') double get bsaTotal;@JsonKey(name: 'pasiScore') double get pasiScore;@JsonKey(name: 'pasi50') bool get pasi50;@JsonKey(name: 'pasi75') bool get pasi75;@JsonKey(name: 'pasi90') bool get pasi90;@JsonKey(name: 'pgaScore') String? get pgaScore;@JsonKey(name: 'dermoscopicVascular') String? get dermoscopicVascular;@JsonKey(name: 'dermoscopicScale') String? get dermoscopicScale;@JsonKey(name: 'dermoscopicBackground') String? get dermoscopicBackground;@JsonKey(name: 'dermoscopicAdditional') String? get dermoscopicAdditional;@JsonKey(name: 'adverseEffects') String? get adverseEffects;@JsonKey(name: 'dlqiScore') int? get dlqiScore;@JsonKey(name: 'napsiTotal') int get napsiTotal;@JsonKey(name: 'flaggedComorbidities') List<String>? get flaggedComorbidities;@JsonKey(name: 'notes') String? get notes;@JsonKey(name: 'createdAt') String? get createdAt;
/// Create a copy of AssessmentResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssessmentResponseCopyWith<AssessmentResponse> get copyWith => _$AssessmentResponseCopyWithImpl<AssessmentResponse>(this as AssessmentResponse, _$identity);

  /// Serializes this AssessmentResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssessmentResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.visitType, visitType) || other.visitType == visitType)&&(identical(other.visitDate, visitDate) || other.visitDate == visitDate)&&(identical(other.bsaTotal, bsaTotal) || other.bsaTotal == bsaTotal)&&(identical(other.pasiScore, pasiScore) || other.pasiScore == pasiScore)&&(identical(other.pasi50, pasi50) || other.pasi50 == pasi50)&&(identical(other.pasi75, pasi75) || other.pasi75 == pasi75)&&(identical(other.pasi90, pasi90) || other.pasi90 == pasi90)&&(identical(other.pgaScore, pgaScore) || other.pgaScore == pgaScore)&&(identical(other.dermoscopicVascular, dermoscopicVascular) || other.dermoscopicVascular == dermoscopicVascular)&&(identical(other.dermoscopicScale, dermoscopicScale) || other.dermoscopicScale == dermoscopicScale)&&(identical(other.dermoscopicBackground, dermoscopicBackground) || other.dermoscopicBackground == dermoscopicBackground)&&(identical(other.dermoscopicAdditional, dermoscopicAdditional) || other.dermoscopicAdditional == dermoscopicAdditional)&&(identical(other.adverseEffects, adverseEffects) || other.adverseEffects == adverseEffects)&&(identical(other.dlqiScore, dlqiScore) || other.dlqiScore == dlqiScore)&&(identical(other.napsiTotal, napsiTotal) || other.napsiTotal == napsiTotal)&&const DeepCollectionEquality().equals(other.flaggedComorbidities, flaggedComorbidities)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,patientId,userId,patientName,visitType,visitDate,bsaTotal,pasiScore,pasi50,pasi75,pasi90,pgaScore,dermoscopicVascular,dermoscopicScale,dermoscopicBackground,dermoscopicAdditional,adverseEffects,dlqiScore,napsiTotal,const DeepCollectionEquality().hash(flaggedComorbidities),notes,createdAt]);

@override
String toString() {
  return 'AssessmentResponse(id: $id, patientId: $patientId, userId: $userId, patientName: $patientName, visitType: $visitType, visitDate: $visitDate, bsaTotal: $bsaTotal, pasiScore: $pasiScore, pasi50: $pasi50, pasi75: $pasi75, pasi90: $pasi90, pgaScore: $pgaScore, dermoscopicVascular: $dermoscopicVascular, dermoscopicScale: $dermoscopicScale, dermoscopicBackground: $dermoscopicBackground, dermoscopicAdditional: $dermoscopicAdditional, adverseEffects: $adverseEffects, dlqiScore: $dlqiScore, napsiTotal: $napsiTotal, flaggedComorbidities: $flaggedComorbidities, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AssessmentResponseCopyWith<$Res>  {
  factory $AssessmentResponseCopyWith(AssessmentResponse value, $Res Function(AssessmentResponse) _then) = _$AssessmentResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'patientId') String patientId,@JsonKey(name: 'userId') String userId,@JsonKey(name: 'patientName') String? patientName,@JsonKey(name: 'visitType') String visitType,@JsonKey(name: 'visitDate') String? visitDate,@JsonKey(name: 'bsaTotal') double bsaTotal,@JsonKey(name: 'pasiScore') double pasiScore,@JsonKey(name: 'pasi50') bool pasi50,@JsonKey(name: 'pasi75') bool pasi75,@JsonKey(name: 'pasi90') bool pasi90,@JsonKey(name: 'pgaScore') String? pgaScore,@JsonKey(name: 'dermoscopicVascular') String? dermoscopicVascular,@JsonKey(name: 'dermoscopicScale') String? dermoscopicScale,@JsonKey(name: 'dermoscopicBackground') String? dermoscopicBackground,@JsonKey(name: 'dermoscopicAdditional') String? dermoscopicAdditional,@JsonKey(name: 'adverseEffects') String? adverseEffects,@JsonKey(name: 'dlqiScore') int? dlqiScore,@JsonKey(name: 'napsiTotal') int napsiTotal,@JsonKey(name: 'flaggedComorbidities') List<String>? flaggedComorbidities,@JsonKey(name: 'notes') String? notes,@JsonKey(name: 'createdAt') String? createdAt
});




}
/// @nodoc
class _$AssessmentResponseCopyWithImpl<$Res>
    implements $AssessmentResponseCopyWith<$Res> {
  _$AssessmentResponseCopyWithImpl(this._self, this._then);

  final AssessmentResponse _self;
  final $Res Function(AssessmentResponse) _then;

/// Create a copy of AssessmentResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? userId = null,Object? patientName = freezed,Object? visitType = null,Object? visitDate = freezed,Object? bsaTotal = null,Object? pasiScore = null,Object? pasi50 = null,Object? pasi75 = null,Object? pasi90 = null,Object? pgaScore = freezed,Object? dermoscopicVascular = freezed,Object? dermoscopicScale = freezed,Object? dermoscopicBackground = freezed,Object? dermoscopicAdditional = freezed,Object? adverseEffects = freezed,Object? dlqiScore = freezed,Object? napsiTotal = null,Object? flaggedComorbidities = freezed,Object? notes = freezed,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,visitType: null == visitType ? _self.visitType : visitType // ignore: cast_nullable_to_non_nullable
as String,visitDate: freezed == visitDate ? _self.visitDate : visitDate // ignore: cast_nullable_to_non_nullable
as String?,bsaTotal: null == bsaTotal ? _self.bsaTotal : bsaTotal // ignore: cast_nullable_to_non_nullable
as double,pasiScore: null == pasiScore ? _self.pasiScore : pasiScore // ignore: cast_nullable_to_non_nullable
as double,pasi50: null == pasi50 ? _self.pasi50 : pasi50 // ignore: cast_nullable_to_non_nullable
as bool,pasi75: null == pasi75 ? _self.pasi75 : pasi75 // ignore: cast_nullable_to_non_nullable
as bool,pasi90: null == pasi90 ? _self.pasi90 : pasi90 // ignore: cast_nullable_to_non_nullable
as bool,pgaScore: freezed == pgaScore ? _self.pgaScore : pgaScore // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicVascular: freezed == dermoscopicVascular ? _self.dermoscopicVascular : dermoscopicVascular // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicScale: freezed == dermoscopicScale ? _self.dermoscopicScale : dermoscopicScale // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicBackground: freezed == dermoscopicBackground ? _self.dermoscopicBackground : dermoscopicBackground // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicAdditional: freezed == dermoscopicAdditional ? _self.dermoscopicAdditional : dermoscopicAdditional // ignore: cast_nullable_to_non_nullable
as String?,adverseEffects: freezed == adverseEffects ? _self.adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as String?,dlqiScore: freezed == dlqiScore ? _self.dlqiScore : dlqiScore // ignore: cast_nullable_to_non_nullable
as int?,napsiTotal: null == napsiTotal ? _self.napsiTotal : napsiTotal // ignore: cast_nullable_to_non_nullable
as int,flaggedComorbidities: freezed == flaggedComorbidities ? _self.flaggedComorbidities : flaggedComorbidities // ignore: cast_nullable_to_non_nullable
as List<String>?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AssessmentResponse].
extension AssessmentResponsePatterns on AssessmentResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssessmentResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssessmentResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssessmentResponse value)  $default,){
final _that = this;
switch (_that) {
case _AssessmentResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssessmentResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AssessmentResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'patientId')  String patientId, @JsonKey(name: 'userId')  String userId, @JsonKey(name: 'patientName')  String? patientName, @JsonKey(name: 'visitType')  String visitType, @JsonKey(name: 'visitDate')  String? visitDate, @JsonKey(name: 'bsaTotal')  double bsaTotal, @JsonKey(name: 'pasiScore')  double pasiScore, @JsonKey(name: 'pasi50')  bool pasi50, @JsonKey(name: 'pasi75')  bool pasi75, @JsonKey(name: 'pasi90')  bool pasi90, @JsonKey(name: 'pgaScore')  String? pgaScore, @JsonKey(name: 'dermoscopicVascular')  String? dermoscopicVascular, @JsonKey(name: 'dermoscopicScale')  String? dermoscopicScale, @JsonKey(name: 'dermoscopicBackground')  String? dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional')  String? dermoscopicAdditional, @JsonKey(name: 'adverseEffects')  String? adverseEffects, @JsonKey(name: 'dlqiScore')  int? dlqiScore, @JsonKey(name: 'napsiTotal')  int napsiTotal, @JsonKey(name: 'flaggedComorbidities')  List<String>? flaggedComorbidities, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'createdAt')  String? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssessmentResponse() when $default != null:
return $default(_that.id,_that.patientId,_that.userId,_that.patientName,_that.visitType,_that.visitDate,_that.bsaTotal,_that.pasiScore,_that.pasi50,_that.pasi75,_that.pasi90,_that.pgaScore,_that.dermoscopicVascular,_that.dermoscopicScale,_that.dermoscopicBackground,_that.dermoscopicAdditional,_that.adverseEffects,_that.dlqiScore,_that.napsiTotal,_that.flaggedComorbidities,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'patientId')  String patientId, @JsonKey(name: 'userId')  String userId, @JsonKey(name: 'patientName')  String? patientName, @JsonKey(name: 'visitType')  String visitType, @JsonKey(name: 'visitDate')  String? visitDate, @JsonKey(name: 'bsaTotal')  double bsaTotal, @JsonKey(name: 'pasiScore')  double pasiScore, @JsonKey(name: 'pasi50')  bool pasi50, @JsonKey(name: 'pasi75')  bool pasi75, @JsonKey(name: 'pasi90')  bool pasi90, @JsonKey(name: 'pgaScore')  String? pgaScore, @JsonKey(name: 'dermoscopicVascular')  String? dermoscopicVascular, @JsonKey(name: 'dermoscopicScale')  String? dermoscopicScale, @JsonKey(name: 'dermoscopicBackground')  String? dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional')  String? dermoscopicAdditional, @JsonKey(name: 'adverseEffects')  String? adverseEffects, @JsonKey(name: 'dlqiScore')  int? dlqiScore, @JsonKey(name: 'napsiTotal')  int napsiTotal, @JsonKey(name: 'flaggedComorbidities')  List<String>? flaggedComorbidities, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'createdAt')  String? createdAt)  $default,) {final _that = this;
switch (_that) {
case _AssessmentResponse():
return $default(_that.id,_that.patientId,_that.userId,_that.patientName,_that.visitType,_that.visitDate,_that.bsaTotal,_that.pasiScore,_that.pasi50,_that.pasi75,_that.pasi90,_that.pgaScore,_that.dermoscopicVascular,_that.dermoscopicScale,_that.dermoscopicBackground,_that.dermoscopicAdditional,_that.adverseEffects,_that.dlqiScore,_that.napsiTotal,_that.flaggedComorbidities,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'patientId')  String patientId, @JsonKey(name: 'userId')  String userId, @JsonKey(name: 'patientName')  String? patientName, @JsonKey(name: 'visitType')  String visitType, @JsonKey(name: 'visitDate')  String? visitDate, @JsonKey(name: 'bsaTotal')  double bsaTotal, @JsonKey(name: 'pasiScore')  double pasiScore, @JsonKey(name: 'pasi50')  bool pasi50, @JsonKey(name: 'pasi75')  bool pasi75, @JsonKey(name: 'pasi90')  bool pasi90, @JsonKey(name: 'pgaScore')  String? pgaScore, @JsonKey(name: 'dermoscopicVascular')  String? dermoscopicVascular, @JsonKey(name: 'dermoscopicScale')  String? dermoscopicScale, @JsonKey(name: 'dermoscopicBackground')  String? dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional')  String? dermoscopicAdditional, @JsonKey(name: 'adverseEffects')  String? adverseEffects, @JsonKey(name: 'dlqiScore')  int? dlqiScore, @JsonKey(name: 'napsiTotal')  int napsiTotal, @JsonKey(name: 'flaggedComorbidities')  List<String>? flaggedComorbidities, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'createdAt')  String? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AssessmentResponse() when $default != null:
return $default(_that.id,_that.patientId,_that.userId,_that.patientName,_that.visitType,_that.visitDate,_that.bsaTotal,_that.pasiScore,_that.pasi50,_that.pasi75,_that.pasi90,_that.pgaScore,_that.dermoscopicVascular,_that.dermoscopicScale,_that.dermoscopicBackground,_that.dermoscopicAdditional,_that.adverseEffects,_that.dlqiScore,_that.napsiTotal,_that.flaggedComorbidities,_that.notes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssessmentResponse implements AssessmentResponse {
  const _AssessmentResponse({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'patientId') required this.patientId, @JsonKey(name: 'userId') required this.userId, @JsonKey(name: 'patientName') this.patientName, @JsonKey(name: 'visitType') this.visitType = 'BASELINE', @JsonKey(name: 'visitDate') this.visitDate, @JsonKey(name: 'bsaTotal') this.bsaTotal = 0.0, @JsonKey(name: 'pasiScore') this.pasiScore = 0.0, @JsonKey(name: 'pasi50') this.pasi50 = false, @JsonKey(name: 'pasi75') this.pasi75 = false, @JsonKey(name: 'pasi90') this.pasi90 = false, @JsonKey(name: 'pgaScore') this.pgaScore, @JsonKey(name: 'dermoscopicVascular') this.dermoscopicVascular, @JsonKey(name: 'dermoscopicScale') this.dermoscopicScale, @JsonKey(name: 'dermoscopicBackground') this.dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional') this.dermoscopicAdditional, @JsonKey(name: 'adverseEffects') this.adverseEffects, @JsonKey(name: 'dlqiScore') this.dlqiScore, @JsonKey(name: 'napsiTotal') this.napsiTotal = 0, @JsonKey(name: 'flaggedComorbidities') final  List<String>? flaggedComorbidities, @JsonKey(name: 'notes') this.notes, @JsonKey(name: 'createdAt') this.createdAt}): _flaggedComorbidities = flaggedComorbidities;
  factory _AssessmentResponse.fromJson(Map<String, dynamic> json) => _$AssessmentResponseFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'patientId') final  String patientId;
@override@JsonKey(name: 'userId') final  String userId;
@override@JsonKey(name: 'patientName') final  String? patientName;
@override@JsonKey(name: 'visitType') final  String visitType;
@override@JsonKey(name: 'visitDate') final  String? visitDate;
@override@JsonKey(name: 'bsaTotal') final  double bsaTotal;
@override@JsonKey(name: 'pasiScore') final  double pasiScore;
@override@JsonKey(name: 'pasi50') final  bool pasi50;
@override@JsonKey(name: 'pasi75') final  bool pasi75;
@override@JsonKey(name: 'pasi90') final  bool pasi90;
@override@JsonKey(name: 'pgaScore') final  String? pgaScore;
@override@JsonKey(name: 'dermoscopicVascular') final  String? dermoscopicVascular;
@override@JsonKey(name: 'dermoscopicScale') final  String? dermoscopicScale;
@override@JsonKey(name: 'dermoscopicBackground') final  String? dermoscopicBackground;
@override@JsonKey(name: 'dermoscopicAdditional') final  String? dermoscopicAdditional;
@override@JsonKey(name: 'adverseEffects') final  String? adverseEffects;
@override@JsonKey(name: 'dlqiScore') final  int? dlqiScore;
@override@JsonKey(name: 'napsiTotal') final  int napsiTotal;
 final  List<String>? _flaggedComorbidities;
@override@JsonKey(name: 'flaggedComorbidities') List<String>? get flaggedComorbidities {
  final value = _flaggedComorbidities;
  if (value == null) return null;
  if (_flaggedComorbidities is EqualUnmodifiableListView) return _flaggedComorbidities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'notes') final  String? notes;
@override@JsonKey(name: 'createdAt') final  String? createdAt;

/// Create a copy of AssessmentResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssessmentResponseCopyWith<_AssessmentResponse> get copyWith => __$AssessmentResponseCopyWithImpl<_AssessmentResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssessmentResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssessmentResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.visitType, visitType) || other.visitType == visitType)&&(identical(other.visitDate, visitDate) || other.visitDate == visitDate)&&(identical(other.bsaTotal, bsaTotal) || other.bsaTotal == bsaTotal)&&(identical(other.pasiScore, pasiScore) || other.pasiScore == pasiScore)&&(identical(other.pasi50, pasi50) || other.pasi50 == pasi50)&&(identical(other.pasi75, pasi75) || other.pasi75 == pasi75)&&(identical(other.pasi90, pasi90) || other.pasi90 == pasi90)&&(identical(other.pgaScore, pgaScore) || other.pgaScore == pgaScore)&&(identical(other.dermoscopicVascular, dermoscopicVascular) || other.dermoscopicVascular == dermoscopicVascular)&&(identical(other.dermoscopicScale, dermoscopicScale) || other.dermoscopicScale == dermoscopicScale)&&(identical(other.dermoscopicBackground, dermoscopicBackground) || other.dermoscopicBackground == dermoscopicBackground)&&(identical(other.dermoscopicAdditional, dermoscopicAdditional) || other.dermoscopicAdditional == dermoscopicAdditional)&&(identical(other.adverseEffects, adverseEffects) || other.adverseEffects == adverseEffects)&&(identical(other.dlqiScore, dlqiScore) || other.dlqiScore == dlqiScore)&&(identical(other.napsiTotal, napsiTotal) || other.napsiTotal == napsiTotal)&&const DeepCollectionEquality().equals(other._flaggedComorbidities, _flaggedComorbidities)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,patientId,userId,patientName,visitType,visitDate,bsaTotal,pasiScore,pasi50,pasi75,pasi90,pgaScore,dermoscopicVascular,dermoscopicScale,dermoscopicBackground,dermoscopicAdditional,adverseEffects,dlqiScore,napsiTotal,const DeepCollectionEquality().hash(_flaggedComorbidities),notes,createdAt]);

@override
String toString() {
  return 'AssessmentResponse(id: $id, patientId: $patientId, userId: $userId, patientName: $patientName, visitType: $visitType, visitDate: $visitDate, bsaTotal: $bsaTotal, pasiScore: $pasiScore, pasi50: $pasi50, pasi75: $pasi75, pasi90: $pasi90, pgaScore: $pgaScore, dermoscopicVascular: $dermoscopicVascular, dermoscopicScale: $dermoscopicScale, dermoscopicBackground: $dermoscopicBackground, dermoscopicAdditional: $dermoscopicAdditional, adverseEffects: $adverseEffects, dlqiScore: $dlqiScore, napsiTotal: $napsiTotal, flaggedComorbidities: $flaggedComorbidities, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AssessmentResponseCopyWith<$Res> implements $AssessmentResponseCopyWith<$Res> {
  factory _$AssessmentResponseCopyWith(_AssessmentResponse value, $Res Function(_AssessmentResponse) _then) = __$AssessmentResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'patientId') String patientId,@JsonKey(name: 'userId') String userId,@JsonKey(name: 'patientName') String? patientName,@JsonKey(name: 'visitType') String visitType,@JsonKey(name: 'visitDate') String? visitDate,@JsonKey(name: 'bsaTotal') double bsaTotal,@JsonKey(name: 'pasiScore') double pasiScore,@JsonKey(name: 'pasi50') bool pasi50,@JsonKey(name: 'pasi75') bool pasi75,@JsonKey(name: 'pasi90') bool pasi90,@JsonKey(name: 'pgaScore') String? pgaScore,@JsonKey(name: 'dermoscopicVascular') String? dermoscopicVascular,@JsonKey(name: 'dermoscopicScale') String? dermoscopicScale,@JsonKey(name: 'dermoscopicBackground') String? dermoscopicBackground,@JsonKey(name: 'dermoscopicAdditional') String? dermoscopicAdditional,@JsonKey(name: 'adverseEffects') String? adverseEffects,@JsonKey(name: 'dlqiScore') int? dlqiScore,@JsonKey(name: 'napsiTotal') int napsiTotal,@JsonKey(name: 'flaggedComorbidities') List<String>? flaggedComorbidities,@JsonKey(name: 'notes') String? notes,@JsonKey(name: 'createdAt') String? createdAt
});




}
/// @nodoc
class __$AssessmentResponseCopyWithImpl<$Res>
    implements _$AssessmentResponseCopyWith<$Res> {
  __$AssessmentResponseCopyWithImpl(this._self, this._then);

  final _AssessmentResponse _self;
  final $Res Function(_AssessmentResponse) _then;

/// Create a copy of AssessmentResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? userId = null,Object? patientName = freezed,Object? visitType = null,Object? visitDate = freezed,Object? bsaTotal = null,Object? pasiScore = null,Object? pasi50 = null,Object? pasi75 = null,Object? pasi90 = null,Object? pgaScore = freezed,Object? dermoscopicVascular = freezed,Object? dermoscopicScale = freezed,Object? dermoscopicBackground = freezed,Object? dermoscopicAdditional = freezed,Object? adverseEffects = freezed,Object? dlqiScore = freezed,Object? napsiTotal = null,Object? flaggedComorbidities = freezed,Object? notes = freezed,Object? createdAt = freezed,}) {
  return _then(_AssessmentResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,visitType: null == visitType ? _self.visitType : visitType // ignore: cast_nullable_to_non_nullable
as String,visitDate: freezed == visitDate ? _self.visitDate : visitDate // ignore: cast_nullable_to_non_nullable
as String?,bsaTotal: null == bsaTotal ? _self.bsaTotal : bsaTotal // ignore: cast_nullable_to_non_nullable
as double,pasiScore: null == pasiScore ? _self.pasiScore : pasiScore // ignore: cast_nullable_to_non_nullable
as double,pasi50: null == pasi50 ? _self.pasi50 : pasi50 // ignore: cast_nullable_to_non_nullable
as bool,pasi75: null == pasi75 ? _self.pasi75 : pasi75 // ignore: cast_nullable_to_non_nullable
as bool,pasi90: null == pasi90 ? _self.pasi90 : pasi90 // ignore: cast_nullable_to_non_nullable
as bool,pgaScore: freezed == pgaScore ? _self.pgaScore : pgaScore // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicVascular: freezed == dermoscopicVascular ? _self.dermoscopicVascular : dermoscopicVascular // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicScale: freezed == dermoscopicScale ? _self.dermoscopicScale : dermoscopicScale // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicBackground: freezed == dermoscopicBackground ? _self.dermoscopicBackground : dermoscopicBackground // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicAdditional: freezed == dermoscopicAdditional ? _self.dermoscopicAdditional : dermoscopicAdditional // ignore: cast_nullable_to_non_nullable
as String?,adverseEffects: freezed == adverseEffects ? _self.adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as String?,dlqiScore: freezed == dlqiScore ? _self.dlqiScore : dlqiScore // ignore: cast_nullable_to_non_nullable
as int?,napsiTotal: null == napsiTotal ? _self.napsiTotal : napsiTotal // ignore: cast_nullable_to_non_nullable
as int,flaggedComorbidities: freezed == flaggedComorbidities ? _self._flaggedComorbidities : flaggedComorbidities // ignore: cast_nullable_to_non_nullable
as List<String>?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
