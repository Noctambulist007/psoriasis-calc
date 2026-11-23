// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_assessment_entry_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateAssessmentEntryRequest {

@JsonKey(name: 'patientId') String get patientId;@JsonKey(name: 'visitType') String get visitType;@JsonKey(name: 'visitDate') String? get visitDate;@JsonKey(name: 'customPasiScore') double? get customPasiScore;@JsonKey(name: 'pgaScore') String? get pgaScore;@JsonKey(name: 'dermoscopicVascular') String? get dermoscopicVascular;@JsonKey(name: 'dermoscopicScale') String? get dermoscopicScale;@JsonKey(name: 'dermoscopicBackground') String? get dermoscopicBackground;@JsonKey(name: 'dermoscopicAdditional') String? get dermoscopicAdditional;@JsonKey(name: 'adverseEffects') String? get adverseEffects;@JsonKey(name: 'dlqiScore') int? get dlqiScore;@JsonKey(name: 'notes') String? get notes;
/// Create a copy of CreateAssessmentEntryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateAssessmentEntryRequestCopyWith<CreateAssessmentEntryRequest> get copyWith => _$CreateAssessmentEntryRequestCopyWithImpl<CreateAssessmentEntryRequest>(this as CreateAssessmentEntryRequest, _$identity);

  /// Serializes this CreateAssessmentEntryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateAssessmentEntryRequest&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.visitType, visitType) || other.visitType == visitType)&&(identical(other.visitDate, visitDate) || other.visitDate == visitDate)&&(identical(other.customPasiScore, customPasiScore) || other.customPasiScore == customPasiScore)&&(identical(other.pgaScore, pgaScore) || other.pgaScore == pgaScore)&&(identical(other.dermoscopicVascular, dermoscopicVascular) || other.dermoscopicVascular == dermoscopicVascular)&&(identical(other.dermoscopicScale, dermoscopicScale) || other.dermoscopicScale == dermoscopicScale)&&(identical(other.dermoscopicBackground, dermoscopicBackground) || other.dermoscopicBackground == dermoscopicBackground)&&(identical(other.dermoscopicAdditional, dermoscopicAdditional) || other.dermoscopicAdditional == dermoscopicAdditional)&&(identical(other.adverseEffects, adverseEffects) || other.adverseEffects == adverseEffects)&&(identical(other.dlqiScore, dlqiScore) || other.dlqiScore == dlqiScore)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,patientId,visitType,visitDate,customPasiScore,pgaScore,dermoscopicVascular,dermoscopicScale,dermoscopicBackground,dermoscopicAdditional,adverseEffects,dlqiScore,notes);

@override
String toString() {
  return 'CreateAssessmentEntryRequest(patientId: $patientId, visitType: $visitType, visitDate: $visitDate, customPasiScore: $customPasiScore, pgaScore: $pgaScore, dermoscopicVascular: $dermoscopicVascular, dermoscopicScale: $dermoscopicScale, dermoscopicBackground: $dermoscopicBackground, dermoscopicAdditional: $dermoscopicAdditional, adverseEffects: $adverseEffects, dlqiScore: $dlqiScore, notes: $notes)';
}


}

/// @nodoc
abstract mixin class $CreateAssessmentEntryRequestCopyWith<$Res>  {
  factory $CreateAssessmentEntryRequestCopyWith(CreateAssessmentEntryRequest value, $Res Function(CreateAssessmentEntryRequest) _then) = _$CreateAssessmentEntryRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'patientId') String patientId,@JsonKey(name: 'visitType') String visitType,@JsonKey(name: 'visitDate') String? visitDate,@JsonKey(name: 'customPasiScore') double? customPasiScore,@JsonKey(name: 'pgaScore') String? pgaScore,@JsonKey(name: 'dermoscopicVascular') String? dermoscopicVascular,@JsonKey(name: 'dermoscopicScale') String? dermoscopicScale,@JsonKey(name: 'dermoscopicBackground') String? dermoscopicBackground,@JsonKey(name: 'dermoscopicAdditional') String? dermoscopicAdditional,@JsonKey(name: 'adverseEffects') String? adverseEffects,@JsonKey(name: 'dlqiScore') int? dlqiScore,@JsonKey(name: 'notes') String? notes
});




}
/// @nodoc
class _$CreateAssessmentEntryRequestCopyWithImpl<$Res>
    implements $CreateAssessmentEntryRequestCopyWith<$Res> {
  _$CreateAssessmentEntryRequestCopyWithImpl(this._self, this._then);

  final CreateAssessmentEntryRequest _self;
  final $Res Function(CreateAssessmentEntryRequest) _then;

/// Create a copy of CreateAssessmentEntryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientId = null,Object? visitType = null,Object? visitDate = freezed,Object? customPasiScore = freezed,Object? pgaScore = freezed,Object? dermoscopicVascular = freezed,Object? dermoscopicScale = freezed,Object? dermoscopicBackground = freezed,Object? dermoscopicAdditional = freezed,Object? adverseEffects = freezed,Object? dlqiScore = freezed,Object? notes = freezed,}) {
  return _then(_self.copyWith(
patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String,visitType: null == visitType ? _self.visitType : visitType // ignore: cast_nullable_to_non_nullable
as String,visitDate: freezed == visitDate ? _self.visitDate : visitDate // ignore: cast_nullable_to_non_nullable
as String?,customPasiScore: freezed == customPasiScore ? _self.customPasiScore : customPasiScore // ignore: cast_nullable_to_non_nullable
as double?,pgaScore: freezed == pgaScore ? _self.pgaScore : pgaScore // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicVascular: freezed == dermoscopicVascular ? _self.dermoscopicVascular : dermoscopicVascular // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicScale: freezed == dermoscopicScale ? _self.dermoscopicScale : dermoscopicScale // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicBackground: freezed == dermoscopicBackground ? _self.dermoscopicBackground : dermoscopicBackground // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicAdditional: freezed == dermoscopicAdditional ? _self.dermoscopicAdditional : dermoscopicAdditional // ignore: cast_nullable_to_non_nullable
as String?,adverseEffects: freezed == adverseEffects ? _self.adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as String?,dlqiScore: freezed == dlqiScore ? _self.dlqiScore : dlqiScore // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateAssessmentEntryRequest].
extension CreateAssessmentEntryRequestPatterns on CreateAssessmentEntryRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateAssessmentEntryRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateAssessmentEntryRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateAssessmentEntryRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateAssessmentEntryRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateAssessmentEntryRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateAssessmentEntryRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'patientId')  String patientId, @JsonKey(name: 'visitType')  String visitType, @JsonKey(name: 'visitDate')  String? visitDate, @JsonKey(name: 'customPasiScore')  double? customPasiScore, @JsonKey(name: 'pgaScore')  String? pgaScore, @JsonKey(name: 'dermoscopicVascular')  String? dermoscopicVascular, @JsonKey(name: 'dermoscopicScale')  String? dermoscopicScale, @JsonKey(name: 'dermoscopicBackground')  String? dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional')  String? dermoscopicAdditional, @JsonKey(name: 'adverseEffects')  String? adverseEffects, @JsonKey(name: 'dlqiScore')  int? dlqiScore, @JsonKey(name: 'notes')  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateAssessmentEntryRequest() when $default != null:
return $default(_that.patientId,_that.visitType,_that.visitDate,_that.customPasiScore,_that.pgaScore,_that.dermoscopicVascular,_that.dermoscopicScale,_that.dermoscopicBackground,_that.dermoscopicAdditional,_that.adverseEffects,_that.dlqiScore,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'patientId')  String patientId, @JsonKey(name: 'visitType')  String visitType, @JsonKey(name: 'visitDate')  String? visitDate, @JsonKey(name: 'customPasiScore')  double? customPasiScore, @JsonKey(name: 'pgaScore')  String? pgaScore, @JsonKey(name: 'dermoscopicVascular')  String? dermoscopicVascular, @JsonKey(name: 'dermoscopicScale')  String? dermoscopicScale, @JsonKey(name: 'dermoscopicBackground')  String? dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional')  String? dermoscopicAdditional, @JsonKey(name: 'adverseEffects')  String? adverseEffects, @JsonKey(name: 'dlqiScore')  int? dlqiScore, @JsonKey(name: 'notes')  String? notes)  $default,) {final _that = this;
switch (_that) {
case _CreateAssessmentEntryRequest():
return $default(_that.patientId,_that.visitType,_that.visitDate,_that.customPasiScore,_that.pgaScore,_that.dermoscopicVascular,_that.dermoscopicScale,_that.dermoscopicBackground,_that.dermoscopicAdditional,_that.adverseEffects,_that.dlqiScore,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'patientId')  String patientId, @JsonKey(name: 'visitType')  String visitType, @JsonKey(name: 'visitDate')  String? visitDate, @JsonKey(name: 'customPasiScore')  double? customPasiScore, @JsonKey(name: 'pgaScore')  String? pgaScore, @JsonKey(name: 'dermoscopicVascular')  String? dermoscopicVascular, @JsonKey(name: 'dermoscopicScale')  String? dermoscopicScale, @JsonKey(name: 'dermoscopicBackground')  String? dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional')  String? dermoscopicAdditional, @JsonKey(name: 'adverseEffects')  String? adverseEffects, @JsonKey(name: 'dlqiScore')  int? dlqiScore, @JsonKey(name: 'notes')  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _CreateAssessmentEntryRequest() when $default != null:
return $default(_that.patientId,_that.visitType,_that.visitDate,_that.customPasiScore,_that.pgaScore,_that.dermoscopicVascular,_that.dermoscopicScale,_that.dermoscopicBackground,_that.dermoscopicAdditional,_that.adverseEffects,_that.dlqiScore,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateAssessmentEntryRequest implements CreateAssessmentEntryRequest {
  const _CreateAssessmentEntryRequest({@JsonKey(name: 'patientId') required this.patientId, @JsonKey(name: 'visitType') this.visitType = 'BASELINE', @JsonKey(name: 'visitDate') this.visitDate, @JsonKey(name: 'customPasiScore') this.customPasiScore, @JsonKey(name: 'pgaScore') this.pgaScore, @JsonKey(name: 'dermoscopicVascular') this.dermoscopicVascular, @JsonKey(name: 'dermoscopicScale') this.dermoscopicScale, @JsonKey(name: 'dermoscopicBackground') this.dermoscopicBackground, @JsonKey(name: 'dermoscopicAdditional') this.dermoscopicAdditional, @JsonKey(name: 'adverseEffects') this.adverseEffects, @JsonKey(name: 'dlqiScore') this.dlqiScore, @JsonKey(name: 'notes') this.notes});
  factory _CreateAssessmentEntryRequest.fromJson(Map<String, dynamic> json) => _$CreateAssessmentEntryRequestFromJson(json);

@override@JsonKey(name: 'patientId') final  String patientId;
@override@JsonKey(name: 'visitType') final  String visitType;
@override@JsonKey(name: 'visitDate') final  String? visitDate;
@override@JsonKey(name: 'customPasiScore') final  double? customPasiScore;
@override@JsonKey(name: 'pgaScore') final  String? pgaScore;
@override@JsonKey(name: 'dermoscopicVascular') final  String? dermoscopicVascular;
@override@JsonKey(name: 'dermoscopicScale') final  String? dermoscopicScale;
@override@JsonKey(name: 'dermoscopicBackground') final  String? dermoscopicBackground;
@override@JsonKey(name: 'dermoscopicAdditional') final  String? dermoscopicAdditional;
@override@JsonKey(name: 'adverseEffects') final  String? adverseEffects;
@override@JsonKey(name: 'dlqiScore') final  int? dlqiScore;
@override@JsonKey(name: 'notes') final  String? notes;

/// Create a copy of CreateAssessmentEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateAssessmentEntryRequestCopyWith<_CreateAssessmentEntryRequest> get copyWith => __$CreateAssessmentEntryRequestCopyWithImpl<_CreateAssessmentEntryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateAssessmentEntryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateAssessmentEntryRequest&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.visitType, visitType) || other.visitType == visitType)&&(identical(other.visitDate, visitDate) || other.visitDate == visitDate)&&(identical(other.customPasiScore, customPasiScore) || other.customPasiScore == customPasiScore)&&(identical(other.pgaScore, pgaScore) || other.pgaScore == pgaScore)&&(identical(other.dermoscopicVascular, dermoscopicVascular) || other.dermoscopicVascular == dermoscopicVascular)&&(identical(other.dermoscopicScale, dermoscopicScale) || other.dermoscopicScale == dermoscopicScale)&&(identical(other.dermoscopicBackground, dermoscopicBackground) || other.dermoscopicBackground == dermoscopicBackground)&&(identical(other.dermoscopicAdditional, dermoscopicAdditional) || other.dermoscopicAdditional == dermoscopicAdditional)&&(identical(other.adverseEffects, adverseEffects) || other.adverseEffects == adverseEffects)&&(identical(other.dlqiScore, dlqiScore) || other.dlqiScore == dlqiScore)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,patientId,visitType,visitDate,customPasiScore,pgaScore,dermoscopicVascular,dermoscopicScale,dermoscopicBackground,dermoscopicAdditional,adverseEffects,dlqiScore,notes);

@override
String toString() {
  return 'CreateAssessmentEntryRequest(patientId: $patientId, visitType: $visitType, visitDate: $visitDate, customPasiScore: $customPasiScore, pgaScore: $pgaScore, dermoscopicVascular: $dermoscopicVascular, dermoscopicScale: $dermoscopicScale, dermoscopicBackground: $dermoscopicBackground, dermoscopicAdditional: $dermoscopicAdditional, adverseEffects: $adverseEffects, dlqiScore: $dlqiScore, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$CreateAssessmentEntryRequestCopyWith<$Res> implements $CreateAssessmentEntryRequestCopyWith<$Res> {
  factory _$CreateAssessmentEntryRequestCopyWith(_CreateAssessmentEntryRequest value, $Res Function(_CreateAssessmentEntryRequest) _then) = __$CreateAssessmentEntryRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'patientId') String patientId,@JsonKey(name: 'visitType') String visitType,@JsonKey(name: 'visitDate') String? visitDate,@JsonKey(name: 'customPasiScore') double? customPasiScore,@JsonKey(name: 'pgaScore') String? pgaScore,@JsonKey(name: 'dermoscopicVascular') String? dermoscopicVascular,@JsonKey(name: 'dermoscopicScale') String? dermoscopicScale,@JsonKey(name: 'dermoscopicBackground') String? dermoscopicBackground,@JsonKey(name: 'dermoscopicAdditional') String? dermoscopicAdditional,@JsonKey(name: 'adverseEffects') String? adverseEffects,@JsonKey(name: 'dlqiScore') int? dlqiScore,@JsonKey(name: 'notes') String? notes
});




}
/// @nodoc
class __$CreateAssessmentEntryRequestCopyWithImpl<$Res>
    implements _$CreateAssessmentEntryRequestCopyWith<$Res> {
  __$CreateAssessmentEntryRequestCopyWithImpl(this._self, this._then);

  final _CreateAssessmentEntryRequest _self;
  final $Res Function(_CreateAssessmentEntryRequest) _then;

/// Create a copy of CreateAssessmentEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientId = null,Object? visitType = null,Object? visitDate = freezed,Object? customPasiScore = freezed,Object? pgaScore = freezed,Object? dermoscopicVascular = freezed,Object? dermoscopicScale = freezed,Object? dermoscopicBackground = freezed,Object? dermoscopicAdditional = freezed,Object? adverseEffects = freezed,Object? dlqiScore = freezed,Object? notes = freezed,}) {
  return _then(_CreateAssessmentEntryRequest(
patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String,visitType: null == visitType ? _self.visitType : visitType // ignore: cast_nullable_to_non_nullable
as String,visitDate: freezed == visitDate ? _self.visitDate : visitDate // ignore: cast_nullable_to_non_nullable
as String?,customPasiScore: freezed == customPasiScore ? _self.customPasiScore : customPasiScore // ignore: cast_nullable_to_non_nullable
as double?,pgaScore: freezed == pgaScore ? _self.pgaScore : pgaScore // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicVascular: freezed == dermoscopicVascular ? _self.dermoscopicVascular : dermoscopicVascular // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicScale: freezed == dermoscopicScale ? _self.dermoscopicScale : dermoscopicScale // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicBackground: freezed == dermoscopicBackground ? _self.dermoscopicBackground : dermoscopicBackground // ignore: cast_nullable_to_non_nullable
as String?,dermoscopicAdditional: freezed == dermoscopicAdditional ? _self.dermoscopicAdditional : dermoscopicAdditional // ignore: cast_nullable_to_non_nullable
as String?,adverseEffects: freezed == adverseEffects ? _self.adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as String?,dlqiScore: freezed == dlqiScore ? _self.dlqiScore : dlqiScore // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
