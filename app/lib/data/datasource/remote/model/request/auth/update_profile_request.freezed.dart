// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_profile_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateProfileRequest {

@JsonKey(name: 'name') String? get name;@JsonKey(name: 'phone') String? get phone;@JsonKey(name: 'email') String? get email;@JsonKey(name: 'specialization') String? get specialization;@JsonKey(name: 'hospital') String? get hospital;@JsonKey(name: 'degrees') String? get degrees;@JsonKey(name: 'regNumber') String? get regNumber;@JsonKey(name: 'bio') String? get bio;@JsonKey(name: 'consultationHours') String? get consultationHours;
/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateProfileRequestCopyWith<UpdateProfileRequest> get copyWith => _$UpdateProfileRequestCopyWithImpl<UpdateProfileRequest>(this as UpdateProfileRequest, _$identity);

  /// Serializes this UpdateProfileRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateProfileRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.hospital, hospital) || other.hospital == hospital)&&(identical(other.degrees, degrees) || other.degrees == degrees)&&(identical(other.regNumber, regNumber) || other.regNumber == regNumber)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.consultationHours, consultationHours) || other.consultationHours == consultationHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,phone,email,specialization,hospital,degrees,regNumber,bio,consultationHours);

@override
String toString() {
  return 'UpdateProfileRequest(name: $name, phone: $phone, email: $email, specialization: $specialization, hospital: $hospital, degrees: $degrees, regNumber: $regNumber, bio: $bio, consultationHours: $consultationHours)';
}


}

/// @nodoc
abstract mixin class $UpdateProfileRequestCopyWith<$Res>  {
  factory $UpdateProfileRequestCopyWith(UpdateProfileRequest value, $Res Function(UpdateProfileRequest) _then) = _$UpdateProfileRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'name') String? name,@JsonKey(name: 'phone') String? phone,@JsonKey(name: 'email') String? email,@JsonKey(name: 'specialization') String? specialization,@JsonKey(name: 'hospital') String? hospital,@JsonKey(name: 'degrees') String? degrees,@JsonKey(name: 'regNumber') String? regNumber,@JsonKey(name: 'bio') String? bio,@JsonKey(name: 'consultationHours') String? consultationHours
});




}
/// @nodoc
class _$UpdateProfileRequestCopyWithImpl<$Res>
    implements $UpdateProfileRequestCopyWith<$Res> {
  _$UpdateProfileRequestCopyWithImpl(this._self, this._then);

  final UpdateProfileRequest _self;
  final $Res Function(UpdateProfileRequest) _then;

/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? phone = freezed,Object? email = freezed,Object? specialization = freezed,Object? hospital = freezed,Object? degrees = freezed,Object? regNumber = freezed,Object? bio = freezed,Object? consultationHours = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,degrees: freezed == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as String?,regNumber: freezed == regNumber ? _self.regNumber : regNumber // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,consultationHours: freezed == consultationHours ? _self.consultationHours : consultationHours // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateProfileRequest].
extension UpdateProfileRequestPatterns on UpdateProfileRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateProfileRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateProfileRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateProfileRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateProfileRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'name')  String? name, @JsonKey(name: 'phone')  String? phone, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'specialization')  String? specialization, @JsonKey(name: 'hospital')  String? hospital, @JsonKey(name: 'degrees')  String? degrees, @JsonKey(name: 'regNumber')  String? regNumber, @JsonKey(name: 'bio')  String? bio, @JsonKey(name: 'consultationHours')  String? consultationHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
return $default(_that.name,_that.phone,_that.email,_that.specialization,_that.hospital,_that.degrees,_that.regNumber,_that.bio,_that.consultationHours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'name')  String? name, @JsonKey(name: 'phone')  String? phone, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'specialization')  String? specialization, @JsonKey(name: 'hospital')  String? hospital, @JsonKey(name: 'degrees')  String? degrees, @JsonKey(name: 'regNumber')  String? regNumber, @JsonKey(name: 'bio')  String? bio, @JsonKey(name: 'consultationHours')  String? consultationHours)  $default,) {final _that = this;
switch (_that) {
case _UpdateProfileRequest():
return $default(_that.name,_that.phone,_that.email,_that.specialization,_that.hospital,_that.degrees,_that.regNumber,_that.bio,_that.consultationHours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'name')  String? name, @JsonKey(name: 'phone')  String? phone, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'specialization')  String? specialization, @JsonKey(name: 'hospital')  String? hospital, @JsonKey(name: 'degrees')  String? degrees, @JsonKey(name: 'regNumber')  String? regNumber, @JsonKey(name: 'bio')  String? bio, @JsonKey(name: 'consultationHours')  String? consultationHours)?  $default,) {final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
return $default(_that.name,_that.phone,_that.email,_that.specialization,_that.hospital,_that.degrees,_that.regNumber,_that.bio,_that.consultationHours);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateProfileRequest implements UpdateProfileRequest {
  const _UpdateProfileRequest({@JsonKey(name: 'name') this.name, @JsonKey(name: 'phone') this.phone, @JsonKey(name: 'email') this.email, @JsonKey(name: 'specialization') this.specialization, @JsonKey(name: 'hospital') this.hospital, @JsonKey(name: 'degrees') this.degrees, @JsonKey(name: 'regNumber') this.regNumber, @JsonKey(name: 'bio') this.bio, @JsonKey(name: 'consultationHours') this.consultationHours});
  factory _UpdateProfileRequest.fromJson(Map<String, dynamic> json) => _$UpdateProfileRequestFromJson(json);

@override@JsonKey(name: 'name') final  String? name;
@override@JsonKey(name: 'phone') final  String? phone;
@override@JsonKey(name: 'email') final  String? email;
@override@JsonKey(name: 'specialization') final  String? specialization;
@override@JsonKey(name: 'hospital') final  String? hospital;
@override@JsonKey(name: 'degrees') final  String? degrees;
@override@JsonKey(name: 'regNumber') final  String? regNumber;
@override@JsonKey(name: 'bio') final  String? bio;
@override@JsonKey(name: 'consultationHours') final  String? consultationHours;

/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateProfileRequestCopyWith<_UpdateProfileRequest> get copyWith => __$UpdateProfileRequestCopyWithImpl<_UpdateProfileRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateProfileRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateProfileRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.hospital, hospital) || other.hospital == hospital)&&(identical(other.degrees, degrees) || other.degrees == degrees)&&(identical(other.regNumber, regNumber) || other.regNumber == regNumber)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.consultationHours, consultationHours) || other.consultationHours == consultationHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,phone,email,specialization,hospital,degrees,regNumber,bio,consultationHours);

@override
String toString() {
  return 'UpdateProfileRequest(name: $name, phone: $phone, email: $email, specialization: $specialization, hospital: $hospital, degrees: $degrees, regNumber: $regNumber, bio: $bio, consultationHours: $consultationHours)';
}


}

/// @nodoc
abstract mixin class _$UpdateProfileRequestCopyWith<$Res> implements $UpdateProfileRequestCopyWith<$Res> {
  factory _$UpdateProfileRequestCopyWith(_UpdateProfileRequest value, $Res Function(_UpdateProfileRequest) _then) = __$UpdateProfileRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'name') String? name,@JsonKey(name: 'phone') String? phone,@JsonKey(name: 'email') String? email,@JsonKey(name: 'specialization') String? specialization,@JsonKey(name: 'hospital') String? hospital,@JsonKey(name: 'degrees') String? degrees,@JsonKey(name: 'regNumber') String? regNumber,@JsonKey(name: 'bio') String? bio,@JsonKey(name: 'consultationHours') String? consultationHours
});




}
/// @nodoc
class __$UpdateProfileRequestCopyWithImpl<$Res>
    implements _$UpdateProfileRequestCopyWith<$Res> {
  __$UpdateProfileRequestCopyWithImpl(this._self, this._then);

  final _UpdateProfileRequest _self;
  final $Res Function(_UpdateProfileRequest) _then;

/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? phone = freezed,Object? email = freezed,Object? specialization = freezed,Object? hospital = freezed,Object? degrees = freezed,Object? regNumber = freezed,Object? bio = freezed,Object? consultationHours = freezed,}) {
  return _then(_UpdateProfileRequest(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,degrees: freezed == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as String?,regNumber: freezed == regNumber ? _self.regNumber : regNumber // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,consultationHours: freezed == consultationHours ? _self.consultationHours : consultationHours // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
