// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patient_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PatientResponse {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'userId') String get userId;@JsonKey(name: 'name') String get name;@JsonKey(name: 'mobileNumber') String? get mobileNumber;@JsonKey(name: 'gender') String? get gender;@JsonKey(name: 'dateOfBirth') String? get dateOfBirth;@JsonKey(name: 'photoUrl') String? get photoUrl;@JsonKey(name: 'notes') String? get notes;@JsonKey(name: 'category') String? get category;@JsonKey(name: 'subcategory') String? get subcategory;@JsonKey(name: 'firstTreatment') String? get firstTreatment;@JsonKey(name: 'secondTreatment') String? get secondTreatment;@JsonKey(name: 'additionalTreatments') dynamic get additionalTreatments;@JsonKey(name: 'previousTreatments') List<String>? get previousTreatments;@JsonKey(name: 'assessments') List<AssessmentResponse>? get assessments;@JsonKey(name: 'createdAt') String? get createdAt;@JsonKey(name: 'updatedAt') String? get updatedAt;
/// Create a copy of PatientResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientResponseCopyWith<PatientResponse> get copyWith => _$PatientResponseCopyWithImpl<PatientResponse>(this as PatientResponse, _$identity);

  /// Serializes this PatientResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.mobileNumber, mobileNumber) || other.mobileNumber == mobileNumber)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.firstTreatment, firstTreatment) || other.firstTreatment == firstTreatment)&&(identical(other.secondTreatment, secondTreatment) || other.secondTreatment == secondTreatment)&&const DeepCollectionEquality().equals(other.additionalTreatments, additionalTreatments)&&const DeepCollectionEquality().equals(other.previousTreatments, previousTreatments)&&const DeepCollectionEquality().equals(other.assessments, assessments)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,name,mobileNumber,gender,dateOfBirth,photoUrl,notes,category,subcategory,firstTreatment,secondTreatment,const DeepCollectionEquality().hash(additionalTreatments),const DeepCollectionEquality().hash(previousTreatments),const DeepCollectionEquality().hash(assessments),createdAt,updatedAt);

@override
String toString() {
  return 'PatientResponse(id: $id, userId: $userId, name: $name, mobileNumber: $mobileNumber, gender: $gender, dateOfBirth: $dateOfBirth, photoUrl: $photoUrl, notes: $notes, category: $category, subcategory: $subcategory, firstTreatment: $firstTreatment, secondTreatment: $secondTreatment, additionalTreatments: $additionalTreatments, previousTreatments: $previousTreatments, assessments: $assessments, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $PatientResponseCopyWith<$Res>  {
  factory $PatientResponseCopyWith(PatientResponse value, $Res Function(PatientResponse) _then) = _$PatientResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'userId') String userId,@JsonKey(name: 'name') String name,@JsonKey(name: 'mobileNumber') String? mobileNumber,@JsonKey(name: 'gender') String? gender,@JsonKey(name: 'dateOfBirth') String? dateOfBirth,@JsonKey(name: 'photoUrl') String? photoUrl,@JsonKey(name: 'notes') String? notes,@JsonKey(name: 'category') String? category,@JsonKey(name: 'subcategory') String? subcategory,@JsonKey(name: 'firstTreatment') String? firstTreatment,@JsonKey(name: 'secondTreatment') String? secondTreatment,@JsonKey(name: 'additionalTreatments') dynamic additionalTreatments,@JsonKey(name: 'previousTreatments') List<String>? previousTreatments,@JsonKey(name: 'assessments') List<AssessmentResponse>? assessments,@JsonKey(name: 'createdAt') String? createdAt,@JsonKey(name: 'updatedAt') String? updatedAt
});




}
/// @nodoc
class _$PatientResponseCopyWithImpl<$Res>
    implements $PatientResponseCopyWith<$Res> {
  _$PatientResponseCopyWithImpl(this._self, this._then);

  final PatientResponse _self;
  final $Res Function(PatientResponse) _then;

/// Create a copy of PatientResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? mobileNumber = freezed,Object? gender = freezed,Object? dateOfBirth = freezed,Object? photoUrl = freezed,Object? notes = freezed,Object? category = freezed,Object? subcategory = freezed,Object? firstTreatment = freezed,Object? secondTreatment = freezed,Object? additionalTreatments = freezed,Object? previousTreatments = freezed,Object? assessments = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mobileNumber: freezed == mobileNumber ? _self.mobileNumber : mobileNumber // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,firstTreatment: freezed == firstTreatment ? _self.firstTreatment : firstTreatment // ignore: cast_nullable_to_non_nullable
as String?,secondTreatment: freezed == secondTreatment ? _self.secondTreatment : secondTreatment // ignore: cast_nullable_to_non_nullable
as String?,additionalTreatments: freezed == additionalTreatments ? _self.additionalTreatments : additionalTreatments // ignore: cast_nullable_to_non_nullable
as dynamic,previousTreatments: freezed == previousTreatments ? _self.previousTreatments : previousTreatments // ignore: cast_nullable_to_non_nullable
as List<String>?,assessments: freezed == assessments ? _self.assessments : assessments // ignore: cast_nullable_to_non_nullable
as List<AssessmentResponse>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PatientResponse].
extension PatientResponsePatterns on PatientResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientResponse value)  $default,){
final _that = this;
switch (_that) {
case _PatientResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PatientResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'userId')  String userId, @JsonKey(name: 'name')  String name, @JsonKey(name: 'mobileNumber')  String? mobileNumber, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dateOfBirth')  String? dateOfBirth, @JsonKey(name: 'photoUrl')  String? photoUrl, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'subcategory')  String? subcategory, @JsonKey(name: 'firstTreatment')  String? firstTreatment, @JsonKey(name: 'secondTreatment')  String? secondTreatment, @JsonKey(name: 'additionalTreatments')  dynamic additionalTreatments, @JsonKey(name: 'previousTreatments')  List<String>? previousTreatments, @JsonKey(name: 'assessments')  List<AssessmentResponse>? assessments, @JsonKey(name: 'createdAt')  String? createdAt, @JsonKey(name: 'updatedAt')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientResponse() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.mobileNumber,_that.gender,_that.dateOfBirth,_that.photoUrl,_that.notes,_that.category,_that.subcategory,_that.firstTreatment,_that.secondTreatment,_that.additionalTreatments,_that.previousTreatments,_that.assessments,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'userId')  String userId, @JsonKey(name: 'name')  String name, @JsonKey(name: 'mobileNumber')  String? mobileNumber, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dateOfBirth')  String? dateOfBirth, @JsonKey(name: 'photoUrl')  String? photoUrl, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'subcategory')  String? subcategory, @JsonKey(name: 'firstTreatment')  String? firstTreatment, @JsonKey(name: 'secondTreatment')  String? secondTreatment, @JsonKey(name: 'additionalTreatments')  dynamic additionalTreatments, @JsonKey(name: 'previousTreatments')  List<String>? previousTreatments, @JsonKey(name: 'assessments')  List<AssessmentResponse>? assessments, @JsonKey(name: 'createdAt')  String? createdAt, @JsonKey(name: 'updatedAt')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PatientResponse():
return $default(_that.id,_that.userId,_that.name,_that.mobileNumber,_that.gender,_that.dateOfBirth,_that.photoUrl,_that.notes,_that.category,_that.subcategory,_that.firstTreatment,_that.secondTreatment,_that.additionalTreatments,_that.previousTreatments,_that.assessments,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'userId')  String userId, @JsonKey(name: 'name')  String name, @JsonKey(name: 'mobileNumber')  String? mobileNumber, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dateOfBirth')  String? dateOfBirth, @JsonKey(name: 'photoUrl')  String? photoUrl, @JsonKey(name: 'notes')  String? notes, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'subcategory')  String? subcategory, @JsonKey(name: 'firstTreatment')  String? firstTreatment, @JsonKey(name: 'secondTreatment')  String? secondTreatment, @JsonKey(name: 'additionalTreatments')  dynamic additionalTreatments, @JsonKey(name: 'previousTreatments')  List<String>? previousTreatments, @JsonKey(name: 'assessments')  List<AssessmentResponse>? assessments, @JsonKey(name: 'createdAt')  String? createdAt, @JsonKey(name: 'updatedAt')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PatientResponse() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.mobileNumber,_that.gender,_that.dateOfBirth,_that.photoUrl,_that.notes,_that.category,_that.subcategory,_that.firstTreatment,_that.secondTreatment,_that.additionalTreatments,_that.previousTreatments,_that.assessments,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PatientResponse implements PatientResponse {
  const _PatientResponse({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'userId') required this.userId, @JsonKey(name: 'name') required this.name, @JsonKey(name: 'mobileNumber') this.mobileNumber, @JsonKey(name: 'gender') this.gender, @JsonKey(name: 'dateOfBirth') this.dateOfBirth, @JsonKey(name: 'photoUrl') this.photoUrl, @JsonKey(name: 'notes') this.notes, @JsonKey(name: 'category') this.category, @JsonKey(name: 'subcategory') this.subcategory, @JsonKey(name: 'firstTreatment') this.firstTreatment, @JsonKey(name: 'secondTreatment') this.secondTreatment, @JsonKey(name: 'additionalTreatments') this.additionalTreatments, @JsonKey(name: 'previousTreatments') final  List<String>? previousTreatments, @JsonKey(name: 'assessments') final  List<AssessmentResponse>? assessments, @JsonKey(name: 'createdAt') this.createdAt, @JsonKey(name: 'updatedAt') this.updatedAt}): _previousTreatments = previousTreatments,_assessments = assessments;
  factory _PatientResponse.fromJson(Map<String, dynamic> json) => _$PatientResponseFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'userId') final  String userId;
@override@JsonKey(name: 'name') final  String name;
@override@JsonKey(name: 'mobileNumber') final  String? mobileNumber;
@override@JsonKey(name: 'gender') final  String? gender;
@override@JsonKey(name: 'dateOfBirth') final  String? dateOfBirth;
@override@JsonKey(name: 'photoUrl') final  String? photoUrl;
@override@JsonKey(name: 'notes') final  String? notes;
@override@JsonKey(name: 'category') final  String? category;
@override@JsonKey(name: 'subcategory') final  String? subcategory;
@override@JsonKey(name: 'firstTreatment') final  String? firstTreatment;
@override@JsonKey(name: 'secondTreatment') final  String? secondTreatment;
@override@JsonKey(name: 'additionalTreatments') final  dynamic additionalTreatments;
 final  List<String>? _previousTreatments;
@override@JsonKey(name: 'previousTreatments') List<String>? get previousTreatments {
  final value = _previousTreatments;
  if (value == null) return null;
  if (_previousTreatments is EqualUnmodifiableListView) return _previousTreatments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<AssessmentResponse>? _assessments;
@override@JsonKey(name: 'assessments') List<AssessmentResponse>? get assessments {
  final value = _assessments;
  if (value == null) return null;
  if (_assessments is EqualUnmodifiableListView) return _assessments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'createdAt') final  String? createdAt;
@override@JsonKey(name: 'updatedAt') final  String? updatedAt;

/// Create a copy of PatientResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientResponseCopyWith<_PatientResponse> get copyWith => __$PatientResponseCopyWithImpl<_PatientResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.mobileNumber, mobileNumber) || other.mobileNumber == mobileNumber)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.firstTreatment, firstTreatment) || other.firstTreatment == firstTreatment)&&(identical(other.secondTreatment, secondTreatment) || other.secondTreatment == secondTreatment)&&const DeepCollectionEquality().equals(other.additionalTreatments, additionalTreatments)&&const DeepCollectionEquality().equals(other._previousTreatments, _previousTreatments)&&const DeepCollectionEquality().equals(other._assessments, _assessments)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,name,mobileNumber,gender,dateOfBirth,photoUrl,notes,category,subcategory,firstTreatment,secondTreatment,const DeepCollectionEquality().hash(additionalTreatments),const DeepCollectionEquality().hash(_previousTreatments),const DeepCollectionEquality().hash(_assessments),createdAt,updatedAt);

@override
String toString() {
  return 'PatientResponse(id: $id, userId: $userId, name: $name, mobileNumber: $mobileNumber, gender: $gender, dateOfBirth: $dateOfBirth, photoUrl: $photoUrl, notes: $notes, category: $category, subcategory: $subcategory, firstTreatment: $firstTreatment, secondTreatment: $secondTreatment, additionalTreatments: $additionalTreatments, previousTreatments: $previousTreatments, assessments: $assessments, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PatientResponseCopyWith<$Res> implements $PatientResponseCopyWith<$Res> {
  factory _$PatientResponseCopyWith(_PatientResponse value, $Res Function(_PatientResponse) _then) = __$PatientResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'userId') String userId,@JsonKey(name: 'name') String name,@JsonKey(name: 'mobileNumber') String? mobileNumber,@JsonKey(name: 'gender') String? gender,@JsonKey(name: 'dateOfBirth') String? dateOfBirth,@JsonKey(name: 'photoUrl') String? photoUrl,@JsonKey(name: 'notes') String? notes,@JsonKey(name: 'category') String? category,@JsonKey(name: 'subcategory') String? subcategory,@JsonKey(name: 'firstTreatment') String? firstTreatment,@JsonKey(name: 'secondTreatment') String? secondTreatment,@JsonKey(name: 'additionalTreatments') dynamic additionalTreatments,@JsonKey(name: 'previousTreatments') List<String>? previousTreatments,@JsonKey(name: 'assessments') List<AssessmentResponse>? assessments,@JsonKey(name: 'createdAt') String? createdAt,@JsonKey(name: 'updatedAt') String? updatedAt
});




}
/// @nodoc
class __$PatientResponseCopyWithImpl<$Res>
    implements _$PatientResponseCopyWith<$Res> {
  __$PatientResponseCopyWithImpl(this._self, this._then);

  final _PatientResponse _self;
  final $Res Function(_PatientResponse) _then;

/// Create a copy of PatientResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? mobileNumber = freezed,Object? gender = freezed,Object? dateOfBirth = freezed,Object? photoUrl = freezed,Object? notes = freezed,Object? category = freezed,Object? subcategory = freezed,Object? firstTreatment = freezed,Object? secondTreatment = freezed,Object? additionalTreatments = freezed,Object? previousTreatments = freezed,Object? assessments = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_PatientResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mobileNumber: freezed == mobileNumber ? _self.mobileNumber : mobileNumber // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,firstTreatment: freezed == firstTreatment ? _self.firstTreatment : firstTreatment // ignore: cast_nullable_to_non_nullable
as String?,secondTreatment: freezed == secondTreatment ? _self.secondTreatment : secondTreatment // ignore: cast_nullable_to_non_nullable
as String?,additionalTreatments: freezed == additionalTreatments ? _self.additionalTreatments : additionalTreatments // ignore: cast_nullable_to_non_nullable
as dynamic,previousTreatments: freezed == previousTreatments ? _self._previousTreatments : previousTreatments // ignore: cast_nullable_to_non_nullable
as List<String>?,assessments: freezed == assessments ? _self._assessments : assessments // ignore: cast_nullable_to_non_nullable
as List<AssessmentResponse>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
