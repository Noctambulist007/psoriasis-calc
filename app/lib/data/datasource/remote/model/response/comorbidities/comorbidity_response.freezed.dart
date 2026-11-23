// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comorbidity_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ComorbidityResponse {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'code') String? get code;@JsonKey(name: 'key') String? get key;@JsonKey(name: 'title') String? get title;@JsonKey(name: 'name') String? get name;@JsonKey(name: 'category') String get category;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'helpText') String? get helpText;@JsonKey(name: 'diagnosticCriteria') String? get diagnosticCriteria;@JsonKey(name: 'specialistReferral') String? get specialistReferral;
/// Create a copy of ComorbidityResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComorbidityResponseCopyWith<ComorbidityResponse> get copyWith => _$ComorbidityResponseCopyWithImpl<ComorbidityResponse>(this as ComorbidityResponse, _$identity);

  /// Serializes this ComorbidityResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComorbidityResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.description, description) || other.description == description)&&(identical(other.helpText, helpText) || other.helpText == helpText)&&(identical(other.diagnosticCriteria, diagnosticCriteria) || other.diagnosticCriteria == diagnosticCriteria)&&(identical(other.specialistReferral, specialistReferral) || other.specialistReferral == specialistReferral));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,key,title,name,category,description,helpText,diagnosticCriteria,specialistReferral);

@override
String toString() {
  return 'ComorbidityResponse(id: $id, code: $code, key: $key, title: $title, name: $name, category: $category, description: $description, helpText: $helpText, diagnosticCriteria: $diagnosticCriteria, specialistReferral: $specialistReferral)';
}


}

/// @nodoc
abstract mixin class $ComorbidityResponseCopyWith<$Res>  {
  factory $ComorbidityResponseCopyWith(ComorbidityResponse value, $Res Function(ComorbidityResponse) _then) = _$ComorbidityResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'code') String? code,@JsonKey(name: 'key') String? key,@JsonKey(name: 'title') String? title,@JsonKey(name: 'name') String? name,@JsonKey(name: 'category') String category,@JsonKey(name: 'description') String? description,@JsonKey(name: 'helpText') String? helpText,@JsonKey(name: 'diagnosticCriteria') String? diagnosticCriteria,@JsonKey(name: 'specialistReferral') String? specialistReferral
});




}
/// @nodoc
class _$ComorbidityResponseCopyWithImpl<$Res>
    implements $ComorbidityResponseCopyWith<$Res> {
  _$ComorbidityResponseCopyWithImpl(this._self, this._then);

  final ComorbidityResponse _self;
  final $Res Function(ComorbidityResponse) _then;

/// Create a copy of ComorbidityResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = freezed,Object? key = freezed,Object? title = freezed,Object? name = freezed,Object? category = null,Object? description = freezed,Object? helpText = freezed,Object? diagnosticCriteria = freezed,Object? specialistReferral = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,helpText: freezed == helpText ? _self.helpText : helpText // ignore: cast_nullable_to_non_nullable
as String?,diagnosticCriteria: freezed == diagnosticCriteria ? _self.diagnosticCriteria : diagnosticCriteria // ignore: cast_nullable_to_non_nullable
as String?,specialistReferral: freezed == specialistReferral ? _self.specialistReferral : specialistReferral // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ComorbidityResponse].
extension ComorbidityResponsePatterns on ComorbidityResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ComorbidityResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ComorbidityResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ComorbidityResponse value)  $default,){
final _that = this;
switch (_that) {
case _ComorbidityResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ComorbidityResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ComorbidityResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'code')  String? code, @JsonKey(name: 'key')  String? key, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'category')  String category, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'helpText')  String? helpText, @JsonKey(name: 'diagnosticCriteria')  String? diagnosticCriteria, @JsonKey(name: 'specialistReferral')  String? specialistReferral)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ComorbidityResponse() when $default != null:
return $default(_that.id,_that.code,_that.key,_that.title,_that.name,_that.category,_that.description,_that.helpText,_that.diagnosticCriteria,_that.specialistReferral);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'code')  String? code, @JsonKey(name: 'key')  String? key, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'category')  String category, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'helpText')  String? helpText, @JsonKey(name: 'diagnosticCriteria')  String? diagnosticCriteria, @JsonKey(name: 'specialistReferral')  String? specialistReferral)  $default,) {final _that = this;
switch (_that) {
case _ComorbidityResponse():
return $default(_that.id,_that.code,_that.key,_that.title,_that.name,_that.category,_that.description,_that.helpText,_that.diagnosticCriteria,_that.specialistReferral);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'code')  String? code, @JsonKey(name: 'key')  String? key, @JsonKey(name: 'title')  String? title, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'category')  String category, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'helpText')  String? helpText, @JsonKey(name: 'diagnosticCriteria')  String? diagnosticCriteria, @JsonKey(name: 'specialistReferral')  String? specialistReferral)?  $default,) {final _that = this;
switch (_that) {
case _ComorbidityResponse() when $default != null:
return $default(_that.id,_that.code,_that.key,_that.title,_that.name,_that.category,_that.description,_that.helpText,_that.diagnosticCriteria,_that.specialistReferral);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ComorbidityResponse implements ComorbidityResponse {
  const _ComorbidityResponse({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'code') this.code, @JsonKey(name: 'key') this.key, @JsonKey(name: 'title') this.title, @JsonKey(name: 'name') this.name, @JsonKey(name: 'category') this.category = '', @JsonKey(name: 'description') this.description, @JsonKey(name: 'helpText') this.helpText, @JsonKey(name: 'diagnosticCriteria') this.diagnosticCriteria, @JsonKey(name: 'specialistReferral') this.specialistReferral});
  factory _ComorbidityResponse.fromJson(Map<String, dynamic> json) => _$ComorbidityResponseFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'code') final  String? code;
@override@JsonKey(name: 'key') final  String? key;
@override@JsonKey(name: 'title') final  String? title;
@override@JsonKey(name: 'name') final  String? name;
@override@JsonKey(name: 'category') final  String category;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'helpText') final  String? helpText;
@override@JsonKey(name: 'diagnosticCriteria') final  String? diagnosticCriteria;
@override@JsonKey(name: 'specialistReferral') final  String? specialistReferral;

/// Create a copy of ComorbidityResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComorbidityResponseCopyWith<_ComorbidityResponse> get copyWith => __$ComorbidityResponseCopyWithImpl<_ComorbidityResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ComorbidityResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ComorbidityResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.description, description) || other.description == description)&&(identical(other.helpText, helpText) || other.helpText == helpText)&&(identical(other.diagnosticCriteria, diagnosticCriteria) || other.diagnosticCriteria == diagnosticCriteria)&&(identical(other.specialistReferral, specialistReferral) || other.specialistReferral == specialistReferral));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,key,title,name,category,description,helpText,diagnosticCriteria,specialistReferral);

@override
String toString() {
  return 'ComorbidityResponse(id: $id, code: $code, key: $key, title: $title, name: $name, category: $category, description: $description, helpText: $helpText, diagnosticCriteria: $diagnosticCriteria, specialistReferral: $specialistReferral)';
}


}

/// @nodoc
abstract mixin class _$ComorbidityResponseCopyWith<$Res> implements $ComorbidityResponseCopyWith<$Res> {
  factory _$ComorbidityResponseCopyWith(_ComorbidityResponse value, $Res Function(_ComorbidityResponse) _then) = __$ComorbidityResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'code') String? code,@JsonKey(name: 'key') String? key,@JsonKey(name: 'title') String? title,@JsonKey(name: 'name') String? name,@JsonKey(name: 'category') String category,@JsonKey(name: 'description') String? description,@JsonKey(name: 'helpText') String? helpText,@JsonKey(name: 'diagnosticCriteria') String? diagnosticCriteria,@JsonKey(name: 'specialistReferral') String? specialistReferral
});




}
/// @nodoc
class __$ComorbidityResponseCopyWithImpl<$Res>
    implements _$ComorbidityResponseCopyWith<$Res> {
  __$ComorbidityResponseCopyWithImpl(this._self, this._then);

  final _ComorbidityResponse _self;
  final $Res Function(_ComorbidityResponse) _then;

/// Create a copy of ComorbidityResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = freezed,Object? key = freezed,Object? title = freezed,Object? name = freezed,Object? category = null,Object? description = freezed,Object? helpText = freezed,Object? diagnosticCriteria = freezed,Object? specialistReferral = freezed,}) {
  return _then(_ComorbidityResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,helpText: freezed == helpText ? _self.helpText : helpText // ignore: cast_nullable_to_non_nullable
as String?,diagnosticCriteria: freezed == diagnosticCriteria ? _self.diagnosticCriteria : diagnosticCriteria // ignore: cast_nullable_to_non_nullable
as String?,specialistReferral: freezed == specialistReferral ? _self.specialistReferral : specialistReferral // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
