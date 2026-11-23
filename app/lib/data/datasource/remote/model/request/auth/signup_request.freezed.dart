// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'signup_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SignupRequest {

@JsonKey(name: 'code') String get code;@JsonKey(name: 'phone') String get phone;@JsonKey(name: 'name') String get name;@JsonKey(name: 'password') String get password;@JsonKey(name: 'email') String? get email;@JsonKey(name: 'specialization') String? get specialization;@JsonKey(name: 'hospital') String? get hospital;@JsonKey(name: 'degrees') String? get degrees;@JsonKey(name: 'regNumber') String? get regNumber;
/// Create a copy of SignupRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignupRequestCopyWith<SignupRequest> get copyWith => _$SignupRequestCopyWithImpl<SignupRequest>(this as SignupRequest, _$identity);

  /// Serializes this SignupRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignupRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.name, name) || other.name == name)&&(identical(other.password, password) || other.password == password)&&(identical(other.email, email) || other.email == email)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.hospital, hospital) || other.hospital == hospital)&&(identical(other.degrees, degrees) || other.degrees == degrees)&&(identical(other.regNumber, regNumber) || other.regNumber == regNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,phone,name,password,email,specialization,hospital,degrees,regNumber);

@override
String toString() {
  return 'SignupRequest(code: $code, phone: $phone, name: $name, password: $password, email: $email, specialization: $specialization, hospital: $hospital, degrees: $degrees, regNumber: $regNumber)';
}


}

/// @nodoc
abstract mixin class $SignupRequestCopyWith<$Res>  {
  factory $SignupRequestCopyWith(SignupRequest value, $Res Function(SignupRequest) _then) = _$SignupRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'code') String code,@JsonKey(name: 'phone') String phone,@JsonKey(name: 'name') String name,@JsonKey(name: 'password') String password,@JsonKey(name: 'email') String? email,@JsonKey(name: 'specialization') String? specialization,@JsonKey(name: 'hospital') String? hospital,@JsonKey(name: 'degrees') String? degrees,@JsonKey(name: 'regNumber') String? regNumber
});




}
/// @nodoc
class _$SignupRequestCopyWithImpl<$Res>
    implements $SignupRequestCopyWith<$Res> {
  _$SignupRequestCopyWithImpl(this._self, this._then);

  final SignupRequest _self;
  final $Res Function(SignupRequest) _then;

/// Create a copy of SignupRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? phone = null,Object? name = null,Object? password = null,Object? email = freezed,Object? specialization = freezed,Object? hospital = freezed,Object? degrees = freezed,Object? regNumber = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,degrees: freezed == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as String?,regNumber: freezed == regNumber ? _self.regNumber : regNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SignupRequest].
extension SignupRequestPatterns on SignupRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignupRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignupRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignupRequest value)  $default,){
final _that = this;
switch (_that) {
case _SignupRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignupRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SignupRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'code')  String code, @JsonKey(name: 'phone')  String phone, @JsonKey(name: 'name')  String name, @JsonKey(name: 'password')  String password, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'specialization')  String? specialization, @JsonKey(name: 'hospital')  String? hospital, @JsonKey(name: 'degrees')  String? degrees, @JsonKey(name: 'regNumber')  String? regNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignupRequest() when $default != null:
return $default(_that.code,_that.phone,_that.name,_that.password,_that.email,_that.specialization,_that.hospital,_that.degrees,_that.regNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'code')  String code, @JsonKey(name: 'phone')  String phone, @JsonKey(name: 'name')  String name, @JsonKey(name: 'password')  String password, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'specialization')  String? specialization, @JsonKey(name: 'hospital')  String? hospital, @JsonKey(name: 'degrees')  String? degrees, @JsonKey(name: 'regNumber')  String? regNumber)  $default,) {final _that = this;
switch (_that) {
case _SignupRequest():
return $default(_that.code,_that.phone,_that.name,_that.password,_that.email,_that.specialization,_that.hospital,_that.degrees,_that.regNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'code')  String code, @JsonKey(name: 'phone')  String phone, @JsonKey(name: 'name')  String name, @JsonKey(name: 'password')  String password, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'specialization')  String? specialization, @JsonKey(name: 'hospital')  String? hospital, @JsonKey(name: 'degrees')  String? degrees, @JsonKey(name: 'regNumber')  String? regNumber)?  $default,) {final _that = this;
switch (_that) {
case _SignupRequest() when $default != null:
return $default(_that.code,_that.phone,_that.name,_that.password,_that.email,_that.specialization,_that.hospital,_that.degrees,_that.regNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SignupRequest implements SignupRequest {
  const _SignupRequest({@JsonKey(name: 'code') required this.code, @JsonKey(name: 'phone') required this.phone, @JsonKey(name: 'name') required this.name, @JsonKey(name: 'password') required this.password, @JsonKey(name: 'email') this.email, @JsonKey(name: 'specialization') this.specialization, @JsonKey(name: 'hospital') this.hospital, @JsonKey(name: 'degrees') this.degrees, @JsonKey(name: 'regNumber') this.regNumber});
  factory _SignupRequest.fromJson(Map<String, dynamic> json) => _$SignupRequestFromJson(json);

@override@JsonKey(name: 'code') final  String code;
@override@JsonKey(name: 'phone') final  String phone;
@override@JsonKey(name: 'name') final  String name;
@override@JsonKey(name: 'password') final  String password;
@override@JsonKey(name: 'email') final  String? email;
@override@JsonKey(name: 'specialization') final  String? specialization;
@override@JsonKey(name: 'hospital') final  String? hospital;
@override@JsonKey(name: 'degrees') final  String? degrees;
@override@JsonKey(name: 'regNumber') final  String? regNumber;

/// Create a copy of SignupRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignupRequestCopyWith<_SignupRequest> get copyWith => __$SignupRequestCopyWithImpl<_SignupRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SignupRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignupRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.name, name) || other.name == name)&&(identical(other.password, password) || other.password == password)&&(identical(other.email, email) || other.email == email)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.hospital, hospital) || other.hospital == hospital)&&(identical(other.degrees, degrees) || other.degrees == degrees)&&(identical(other.regNumber, regNumber) || other.regNumber == regNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,phone,name,password,email,specialization,hospital,degrees,regNumber);

@override
String toString() {
  return 'SignupRequest(code: $code, phone: $phone, name: $name, password: $password, email: $email, specialization: $specialization, hospital: $hospital, degrees: $degrees, regNumber: $regNumber)';
}


}

/// @nodoc
abstract mixin class _$SignupRequestCopyWith<$Res> implements $SignupRequestCopyWith<$Res> {
  factory _$SignupRequestCopyWith(_SignupRequest value, $Res Function(_SignupRequest) _then) = __$SignupRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'code') String code,@JsonKey(name: 'phone') String phone,@JsonKey(name: 'name') String name,@JsonKey(name: 'password') String password,@JsonKey(name: 'email') String? email,@JsonKey(name: 'specialization') String? specialization,@JsonKey(name: 'hospital') String? hospital,@JsonKey(name: 'degrees') String? degrees,@JsonKey(name: 'regNumber') String? regNumber
});




}
/// @nodoc
class __$SignupRequestCopyWithImpl<$Res>
    implements _$SignupRequestCopyWith<$Res> {
  __$SignupRequestCopyWithImpl(this._self, this._then);

  final _SignupRequest _self;
  final $Res Function(_SignupRequest) _then;

/// Create a copy of SignupRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? phone = null,Object? name = null,Object? password = null,Object? email = freezed,Object? specialization = freezed,Object? hospital = freezed,Object? degrees = freezed,Object? regNumber = freezed,}) {
  return _then(_SignupRequest(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,degrees: freezed == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as String?,regNumber: freezed == regNumber ? _self.regNumber : regNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
