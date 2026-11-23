// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'score_image_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScoreImageResponse {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'title') String get title;@JsonKey(name: 'category') String get category;@JsonKey(name: 'score') int get score;@JsonKey(name: 'grade') int? get grade;@JsonKey(name: 'imageUrl') String get imageUrl;@JsonKey(name: 'description') String? get description;
/// Create a copy of ScoreImageResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScoreImageResponseCopyWith<ScoreImageResponse> get copyWith => _$ScoreImageResponseCopyWithImpl<ScoreImageResponse>(this as ScoreImageResponse, _$identity);

  /// Serializes this ScoreImageResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScoreImageResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.score, score) || other.score == score)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,category,score,grade,imageUrl,description);

@override
String toString() {
  return 'ScoreImageResponse(id: $id, title: $title, category: $category, score: $score, grade: $grade, imageUrl: $imageUrl, description: $description)';
}


}

/// @nodoc
abstract mixin class $ScoreImageResponseCopyWith<$Res>  {
  factory $ScoreImageResponseCopyWith(ScoreImageResponse value, $Res Function(ScoreImageResponse) _then) = _$ScoreImageResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'title') String title,@JsonKey(name: 'category') String category,@JsonKey(name: 'score') int score,@JsonKey(name: 'grade') int? grade,@JsonKey(name: 'imageUrl') String imageUrl,@JsonKey(name: 'description') String? description
});




}
/// @nodoc
class _$ScoreImageResponseCopyWithImpl<$Res>
    implements $ScoreImageResponseCopyWith<$Res> {
  _$ScoreImageResponseCopyWithImpl(this._self, this._then);

  final ScoreImageResponse _self;
  final $Res Function(ScoreImageResponse) _then;

/// Create a copy of ScoreImageResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? category = null,Object? score = null,Object? grade = freezed,Object? imageUrl = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as int?,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScoreImageResponse].
extension ScoreImageResponsePatterns on ScoreImageResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScoreImageResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScoreImageResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScoreImageResponse value)  $default,){
final _that = this;
switch (_that) {
case _ScoreImageResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScoreImageResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ScoreImageResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'category')  String category, @JsonKey(name: 'score')  int score, @JsonKey(name: 'grade')  int? grade, @JsonKey(name: 'imageUrl')  String imageUrl, @JsonKey(name: 'description')  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScoreImageResponse() when $default != null:
return $default(_that.id,_that.title,_that.category,_that.score,_that.grade,_that.imageUrl,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'category')  String category, @JsonKey(name: 'score')  int score, @JsonKey(name: 'grade')  int? grade, @JsonKey(name: 'imageUrl')  String imageUrl, @JsonKey(name: 'description')  String? description)  $default,) {final _that = this;
switch (_that) {
case _ScoreImageResponse():
return $default(_that.id,_that.title,_that.category,_that.score,_that.grade,_that.imageUrl,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'category')  String category, @JsonKey(name: 'score')  int score, @JsonKey(name: 'grade')  int? grade, @JsonKey(name: 'imageUrl')  String imageUrl, @JsonKey(name: 'description')  String? description)?  $default,) {final _that = this;
switch (_that) {
case _ScoreImageResponse() when $default != null:
return $default(_that.id,_that.title,_that.category,_that.score,_that.grade,_that.imageUrl,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScoreImageResponse implements ScoreImageResponse {
  const _ScoreImageResponse({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'title') this.title = '', @JsonKey(name: 'category') this.category = '', @JsonKey(name: 'score') this.score = 0, @JsonKey(name: 'grade') this.grade, @JsonKey(name: 'imageUrl') this.imageUrl = '', @JsonKey(name: 'description') this.description});
  factory _ScoreImageResponse.fromJson(Map<String, dynamic> json) => _$ScoreImageResponseFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'title') final  String title;
@override@JsonKey(name: 'category') final  String category;
@override@JsonKey(name: 'score') final  int score;
@override@JsonKey(name: 'grade') final  int? grade;
@override@JsonKey(name: 'imageUrl') final  String imageUrl;
@override@JsonKey(name: 'description') final  String? description;

/// Create a copy of ScoreImageResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScoreImageResponseCopyWith<_ScoreImageResponse> get copyWith => __$ScoreImageResponseCopyWithImpl<_ScoreImageResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScoreImageResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScoreImageResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.score, score) || other.score == score)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,category,score,grade,imageUrl,description);

@override
String toString() {
  return 'ScoreImageResponse(id: $id, title: $title, category: $category, score: $score, grade: $grade, imageUrl: $imageUrl, description: $description)';
}


}

/// @nodoc
abstract mixin class _$ScoreImageResponseCopyWith<$Res> implements $ScoreImageResponseCopyWith<$Res> {
  factory _$ScoreImageResponseCopyWith(_ScoreImageResponse value, $Res Function(_ScoreImageResponse) _then) = __$ScoreImageResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'title') String title,@JsonKey(name: 'category') String category,@JsonKey(name: 'score') int score,@JsonKey(name: 'grade') int? grade,@JsonKey(name: 'imageUrl') String imageUrl,@JsonKey(name: 'description') String? description
});




}
/// @nodoc
class __$ScoreImageResponseCopyWithImpl<$Res>
    implements _$ScoreImageResponseCopyWith<$Res> {
  __$ScoreImageResponseCopyWithImpl(this._self, this._then);

  final _ScoreImageResponse _self;
  final $Res Function(_ScoreImageResponse) _then;

/// Create a copy of ScoreImageResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? category = null,Object? score = null,Object? grade = freezed,Object? imageUrl = null,Object? description = freezed,}) {
  return _then(_ScoreImageResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as int?,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
