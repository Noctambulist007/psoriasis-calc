// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_patient_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreatePatientRequest {

@JsonKey(name: 'name') String get name;@JsonKey(name: 'mobileNumber') String? get mobileNumber;@JsonKey(name: 'gender') String? get gender;@JsonKey(name: 'dateOfBirth') String? get dateOfBirth;@JsonKey(name: 'category') String? get category;@JsonKey(name: 'subcategory') String? get subcategory;@JsonKey(name: 'firstTreatment') String? get firstTreatment;@JsonKey(name: 'secondTreatment') String? get secondTreatment;@JsonKey(name: 'additionalTreatments') dynamic get additionalTreatments;@JsonKey(name: 'notes') String? get notes;@JsonKey(name: 'previousTreatments') List<String>? get previousTreatments;
/// Create a copy of CreatePatientRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatePatientRequestCopyWith<CreatePatientRequest> get copyWith => _$CreatePatientRequestCopyWithImpl<CreatePatientRequest>(this as CreatePatientRequest, _$identity);

  /// Serializes this CreatePatientRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatePatientRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.mobileNumber, mobileNumber) || other.mobileNumber == mobileNumber)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.firstTreatment, firstTreatment) || other.firstTreatment == firstTreatment)&&(identical(other.secondTreatment, secondTreatment) || other.secondTreatment == secondTreatment)&&const DeepCollectionEquality().equals(other.additionalTreatments, additionalTreatments)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.previousTreatments, previousTreatments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,mobileNumber,gender,dateOfBirth,category,subcategory,firstTreatment,secondTreatment,const DeepCollectionEquality().hash(additionalTreatments),notes,const DeepCollectionEquality().hash(previousTreatments));

@override
String toString() {
  return 'CreatePatientRequest(name: $name, mobileNumber: $mobileNumber, gender: $gender, dateOfBirth: $dateOfBirth, category: $category, subcategory: $subcategory, firstTreatment: $firstTreatment, secondTreatment: $secondTreatment, additionalTreatments: $additionalTreatments, notes: $notes, previousTreatments: $previousTreatments)';
}


}

/// @nodoc
abstract mixin class $CreatePatientRequestCopyWith<$Res>  {
  factory $CreatePatientRequestCopyWith(CreatePatientRequest value, $Res Function(CreatePatientRequest) _then) = _$CreatePatientRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'name') String name,@JsonKey(name: 'mobileNumber') String? mobileNumber,@JsonKey(name: 'gender') String? gender,@JsonKey(name: 'dateOfBirth') String? dateOfBirth,@JsonKey(name: 'category') String? category,@JsonKey(name: 'subcategory') String? subcategory,@JsonKey(name: 'firstTreatment') String? firstTreatment,@JsonKey(name: 'secondTreatment') String? secondTreatment,@JsonKey(name: 'additionalTreatments') dynamic additionalTreatments,@JsonKey(name: 'notes') String? notes,@JsonKey(name: 'previousTreatments') List<String>? previousTreatments
});




}
/// @nodoc
class _$CreatePatientRequestCopyWithImpl<$Res>
    implements $CreatePatientRequestCopyWith<$Res> {
  _$CreatePatientRequestCopyWithImpl(this._self, this._then);

  final CreatePatientRequest _self;
  final $Res Function(CreatePatientRequest) _then;

/// Create a copy of CreatePatientRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? mobileNumber = freezed,Object? gender = freezed,Object? dateOfBirth = freezed,Object? category = freezed,Object? subcategory = freezed,Object? firstTreatment = freezed,Object? secondTreatment = freezed,Object? additionalTreatments = freezed,Object? notes = freezed,Object? previousTreatments = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mobileNumber: freezed == mobileNumber ? _self.mobileNumber : mobileNumber // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,firstTreatment: freezed == firstTreatment ? _self.firstTreatment : firstTreatment // ignore: cast_nullable_to_non_nullable
as String?,secondTreatment: freezed == secondTreatment ? _self.secondTreatment : secondTreatment // ignore: cast_nullable_to_non_nullable
as String?,additionalTreatments: freezed == additionalTreatments ? _self.additionalTreatments : additionalTreatments // ignore: cast_nullable_to_non_nullable
as dynamic,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,previousTreatments: freezed == previousTreatments ? _self.previousTreatments : previousTreatments // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatePatientRequest].
extension CreatePatientRequestPatterns on CreatePatientRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatePatientRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatePatientRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatePatientRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreatePatientRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatePatientRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreatePatientRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'name')  String name, @JsonKey(name: 'mobileNumber')  String? mobileNumber, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dateOfBirth')  String? dateOfBirth, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'subcategory')  String? subcategory, @JsonKey(name: 'firstTreatment')  String? firstTreatment, @JsonKey(name: 'secondTreatment')  String? secondTreatment, @JsonKey(name: 'additionalTreatments')  dynamic additionalTreatments, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'previousTreatments')  List<String>? previousTreatments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatePatientRequest() when $default != null:
return $default(_that.name,_that.mobileNumber,_that.gender,_that.dateOfBirth,_that.category,_that.subcategory,_that.firstTreatment,_that.secondTreatment,_that.additionalTreatments,_that.notes,_that.previousTreatments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'name')  String name, @JsonKey(name: 'mobileNumber')  String? mobileNumber, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dateOfBirth')  String? dateOfBirth, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'subcategory')  String? subcategory, @JsonKey(name: 'firstTreatment')  String? firstTreatment, @JsonKey(name: 'secondTreatment')  String? secondTreatment, @JsonKey(name: 'additionalTreatments')  dynamic additionalTreatments, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'previousTreatments')  List<String>? previousTreatments)  $default,) {final _that = this;
switch (_that) {
case _CreatePatientRequest():
return $default(_that.name,_that.mobileNumber,_that.gender,_that.dateOfBirth,_that.category,_that.subcategory,_that.firstTreatment,_that.secondTreatment,_that.additionalTreatments,_that.notes,_that.previousTreatments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'name')  String name, @JsonKey(name: 'mobileNumber')  String? mobileNumber, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dateOfBirth')  String? dateOfBirth, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'subcategory')  String? subcategory, @JsonKey(name: 'firstTreatment')  String? firstTreatment, @JsonKey(name: 'secondTreatment')  String? secondTreatment, @JsonKey(name: 'additionalTreatments')  dynamic additionalTreatments, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'previousTreatments')  List<String>? previousTreatments)?  $default,) {final _that = this;
switch (_that) {
case _CreatePatientRequest() when $default != null:
return $default(_that.name,_that.mobileNumber,_that.gender,_that.dateOfBirth,_that.category,_that.subcategory,_that.firstTreatment,_that.secondTreatment,_that.additionalTreatments,_that.notes,_that.previousTreatments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreatePatientRequest implements CreatePatientRequest {
  const _CreatePatientRequest({@JsonKey(name: 'name') required this.name, @JsonKey(name: 'mobileNumber') this.mobileNumber, @JsonKey(name: 'gender') this.gender, @JsonKey(name: 'dateOfBirth') this.dateOfBirth, @JsonKey(name: 'category') this.category, @JsonKey(name: 'subcategory') this.subcategory, @JsonKey(name: 'firstTreatment') this.firstTreatment, @JsonKey(name: 'secondTreatment') this.secondTreatment, @JsonKey(name: 'additionalTreatments') this.additionalTreatments, @JsonKey(name: 'notes') this.notes, @JsonKey(name: 'previousTreatments') final  List<String>? previousTreatments}): _previousTreatments = previousTreatments;
  factory _CreatePatientRequest.fromJson(Map<String, dynamic> json) => _$CreatePatientRequestFromJson(json);

@override@JsonKey(name: 'name') final  String name;
@override@JsonKey(name: 'mobileNumber') final  String? mobileNumber;
@override@JsonKey(name: 'gender') final  String? gender;
@override@JsonKey(name: 'dateOfBirth') final  String? dateOfBirth;
@override@JsonKey(name: 'category') final  String? category;
@override@JsonKey(name: 'subcategory') final  String? subcategory;
@override@JsonKey(name: 'firstTreatment') final  String? firstTreatment;
@override@JsonKey(name: 'secondTreatment') final  String? secondTreatment;
@override@JsonKey(name: 'additionalTreatments') final  dynamic additionalTreatments;
@override@JsonKey(name: 'notes') final  String? notes;
 final  List<String>? _previousTreatments;
@override@JsonKey(name: 'previousTreatments') List<String>? get previousTreatments {
  final value = _previousTreatments;
  if (value == null) return null;
  if (_previousTreatments is EqualUnmodifiableListView) return _previousTreatments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of CreatePatientRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatePatientRequestCopyWith<_CreatePatientRequest> get copyWith => __$CreatePatientRequestCopyWithImpl<_CreatePatientRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatePatientRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatePatientRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.mobileNumber, mobileNumber) || other.mobileNumber == mobileNumber)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.firstTreatment, firstTreatment) || other.firstTreatment == firstTreatment)&&(identical(other.secondTreatment, secondTreatment) || other.secondTreatment == secondTreatment)&&const DeepCollectionEquality().equals(other.additionalTreatments, additionalTreatments)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other._previousTreatments, _previousTreatments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,mobileNumber,gender,dateOfBirth,category,subcategory,firstTreatment,secondTreatment,const DeepCollectionEquality().hash(additionalTreatments),notes,const DeepCollectionEquality().hash(_previousTreatments));

@override
String toString() {
  return 'CreatePatientRequest(name: $name, mobileNumber: $mobileNumber, gender: $gender, dateOfBirth: $dateOfBirth, category: $category, subcategory: $subcategory, firstTreatment: $firstTreatment, secondTreatment: $secondTreatment, additionalTreatments: $additionalTreatments, notes: $notes, previousTreatments: $previousTreatments)';
}


}

/// @nodoc
abstract mixin class _$CreatePatientRequestCopyWith<$Res> implements $CreatePatientRequestCopyWith<$Res> {
  factory _$CreatePatientRequestCopyWith(_CreatePatientRequest value, $Res Function(_CreatePatientRequest) _then) = __$CreatePatientRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'name') String name,@JsonKey(name: 'mobileNumber') String? mobileNumber,@JsonKey(name: 'gender') String? gender,@JsonKey(name: 'dateOfBirth') String? dateOfBirth,@JsonKey(name: 'category') String? category,@JsonKey(name: 'subcategory') String? subcategory,@JsonKey(name: 'firstTreatment') String? firstTreatment,@JsonKey(name: 'secondTreatment') String? secondTreatment,@JsonKey(name: 'additionalTreatments') dynamic additionalTreatments,@JsonKey(name: 'notes') String? notes,@JsonKey(name: 'previousTreatments') List<String>? previousTreatments
});




}
/// @nodoc
class __$CreatePatientRequestCopyWithImpl<$Res>
    implements _$CreatePatientRequestCopyWith<$Res> {
  __$CreatePatientRequestCopyWithImpl(this._self, this._then);

  final _CreatePatientRequest _self;
  final $Res Function(_CreatePatientRequest) _then;

/// Create a copy of CreatePatientRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? mobileNumber = freezed,Object? gender = freezed,Object? dateOfBirth = freezed,Object? category = freezed,Object? subcategory = freezed,Object? firstTreatment = freezed,Object? secondTreatment = freezed,Object? additionalTreatments = freezed,Object? notes = freezed,Object? previousTreatments = freezed,}) {
  return _then(_CreatePatientRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mobileNumber: freezed == mobileNumber ? _self.mobileNumber : mobileNumber // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,firstTreatment: freezed == firstTreatment ? _self.firstTreatment : firstTreatment // ignore: cast_nullable_to_non_nullable
as String?,secondTreatment: freezed == secondTreatment ? _self.secondTreatment : secondTreatment // ignore: cast_nullable_to_non_nullable
as String?,additionalTreatments: freezed == additionalTreatments ? _self.additionalTreatments : additionalTreatments // ignore: cast_nullable_to_non_nullable
as dynamic,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,previousTreatments: freezed == previousTreatments ? _self._previousTreatments : previousTreatments // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
