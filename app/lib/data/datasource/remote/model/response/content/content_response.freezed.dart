// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentResponse {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'title') String get title;@JsonKey(name: 'slug') String get slug;@JsonKey(name: 'summary') String? get summary;@JsonKey(name: 'htmlContent') String? get htmlContent;@JsonKey(name: 'contentHtml') String? get contentHtml;@JsonKey(name: 'category') String? get category;@JsonKey(name: 'coverImageUrl') String? get coverImageUrl;@JsonKey(name: 'readingTimeMinutes') int get readingTimeMinutes;@JsonKey(name: 'isPublished') bool get isPublished;@JsonKey(name: 'createdAt') String? get createdAt;@JsonKey(name: 'updatedAt') String? get updatedAt;
/// Create a copy of ContentResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentResponseCopyWith<ContentResponse> get copyWith => _$ContentResponseCopyWithImpl<ContentResponse>(this as ContentResponse, _$identity);

  /// Serializes this ContentResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.htmlContent, htmlContent) || other.htmlContent == htmlContent)&&(identical(other.contentHtml, contentHtml) || other.contentHtml == contentHtml)&&(identical(other.category, category) || other.category == category)&&(identical(other.coverImageUrl, coverImageUrl) || other.coverImageUrl == coverImageUrl)&&(identical(other.readingTimeMinutes, readingTimeMinutes) || other.readingTimeMinutes == readingTimeMinutes)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,slug,summary,htmlContent,contentHtml,category,coverImageUrl,readingTimeMinutes,isPublished,createdAt,updatedAt);

@override
String toString() {
  return 'ContentResponse(id: $id, title: $title, slug: $slug, summary: $summary, htmlContent: $htmlContent, contentHtml: $contentHtml, category: $category, coverImageUrl: $coverImageUrl, readingTimeMinutes: $readingTimeMinutes, isPublished: $isPublished, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $ContentResponseCopyWith<$Res>  {
  factory $ContentResponseCopyWith(ContentResponse value, $Res Function(ContentResponse) _then) = _$ContentResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'title') String title,@JsonKey(name: 'slug') String slug,@JsonKey(name: 'summary') String? summary,@JsonKey(name: 'htmlContent') String? htmlContent,@JsonKey(name: 'contentHtml') String? contentHtml,@JsonKey(name: 'category') String? category,@JsonKey(name: 'coverImageUrl') String? coverImageUrl,@JsonKey(name: 'readingTimeMinutes') int readingTimeMinutes,@JsonKey(name: 'isPublished') bool isPublished,@JsonKey(name: 'createdAt') String? createdAt,@JsonKey(name: 'updatedAt') String? updatedAt
});




}
/// @nodoc
class _$ContentResponseCopyWithImpl<$Res>
    implements $ContentResponseCopyWith<$Res> {
  _$ContentResponseCopyWithImpl(this._self, this._then);

  final ContentResponse _self;
  final $Res Function(ContentResponse) _then;

/// Create a copy of ContentResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? slug = null,Object? summary = freezed,Object? htmlContent = freezed,Object? contentHtml = freezed,Object? category = freezed,Object? coverImageUrl = freezed,Object? readingTimeMinutes = null,Object? isPublished = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,htmlContent: freezed == htmlContent ? _self.htmlContent : htmlContent // ignore: cast_nullable_to_non_nullable
as String?,contentHtml: freezed == contentHtml ? _self.contentHtml : contentHtml // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,coverImageUrl: freezed == coverImageUrl ? _self.coverImageUrl : coverImageUrl // ignore: cast_nullable_to_non_nullable
as String?,readingTimeMinutes: null == readingTimeMinutes ? _self.readingTimeMinutes : readingTimeMinutes // ignore: cast_nullable_to_non_nullable
as int,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentResponse].
extension ContentResponsePatterns on ContentResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentResponse value)  $default,){
final _that = this;
switch (_that) {
case _ContentResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ContentResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'slug')  String slug, @JsonKey(name: 'summary')  String? summary, @JsonKey(name: 'htmlContent')  String? htmlContent, @JsonKey(name: 'contentHtml')  String? contentHtml, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'coverImageUrl')  String? coverImageUrl, @JsonKey(name: 'readingTimeMinutes')  int readingTimeMinutes, @JsonKey(name: 'isPublished')  bool isPublished, @JsonKey(name: 'createdAt')  String? createdAt, @JsonKey(name: 'updatedAt')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentResponse() when $default != null:
return $default(_that.id,_that.title,_that.slug,_that.summary,_that.htmlContent,_that.contentHtml,_that.category,_that.coverImageUrl,_that.readingTimeMinutes,_that.isPublished,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'slug')  String slug, @JsonKey(name: 'summary')  String? summary, @JsonKey(name: 'htmlContent')  String? htmlContent, @JsonKey(name: 'contentHtml')  String? contentHtml, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'coverImageUrl')  String? coverImageUrl, @JsonKey(name: 'readingTimeMinutes')  int readingTimeMinutes, @JsonKey(name: 'isPublished')  bool isPublished, @JsonKey(name: 'createdAt')  String? createdAt, @JsonKey(name: 'updatedAt')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ContentResponse():
return $default(_that.id,_that.title,_that.slug,_that.summary,_that.htmlContent,_that.contentHtml,_that.category,_that.coverImageUrl,_that.readingTimeMinutes,_that.isPublished,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'slug')  String slug, @JsonKey(name: 'summary')  String? summary, @JsonKey(name: 'htmlContent')  String? htmlContent, @JsonKey(name: 'contentHtml')  String? contentHtml, @JsonKey(name: 'category')  String? category, @JsonKey(name: 'coverImageUrl')  String? coverImageUrl, @JsonKey(name: 'readingTimeMinutes')  int readingTimeMinutes, @JsonKey(name: 'isPublished')  bool isPublished, @JsonKey(name: 'createdAt')  String? createdAt, @JsonKey(name: 'updatedAt')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ContentResponse() when $default != null:
return $default(_that.id,_that.title,_that.slug,_that.summary,_that.htmlContent,_that.contentHtml,_that.category,_that.coverImageUrl,_that.readingTimeMinutes,_that.isPublished,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentResponse implements ContentResponse {
  const _ContentResponse({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'title') this.title = '', @JsonKey(name: 'slug') this.slug = '', @JsonKey(name: 'summary') this.summary, @JsonKey(name: 'htmlContent') this.htmlContent, @JsonKey(name: 'contentHtml') this.contentHtml, @JsonKey(name: 'category') this.category, @JsonKey(name: 'coverImageUrl') this.coverImageUrl, @JsonKey(name: 'readingTimeMinutes') this.readingTimeMinutes = 5, @JsonKey(name: 'isPublished') this.isPublished = true, @JsonKey(name: 'createdAt') this.createdAt, @JsonKey(name: 'updatedAt') this.updatedAt});
  factory _ContentResponse.fromJson(Map<String, dynamic> json) => _$ContentResponseFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'title') final  String title;
@override@JsonKey(name: 'slug') final  String slug;
@override@JsonKey(name: 'summary') final  String? summary;
@override@JsonKey(name: 'htmlContent') final  String? htmlContent;
@override@JsonKey(name: 'contentHtml') final  String? contentHtml;
@override@JsonKey(name: 'category') final  String? category;
@override@JsonKey(name: 'coverImageUrl') final  String? coverImageUrl;
@override@JsonKey(name: 'readingTimeMinutes') final  int readingTimeMinutes;
@override@JsonKey(name: 'isPublished') final  bool isPublished;
@override@JsonKey(name: 'createdAt') final  String? createdAt;
@override@JsonKey(name: 'updatedAt') final  String? updatedAt;

/// Create a copy of ContentResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentResponseCopyWith<_ContentResponse> get copyWith => __$ContentResponseCopyWithImpl<_ContentResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.htmlContent, htmlContent) || other.htmlContent == htmlContent)&&(identical(other.contentHtml, contentHtml) || other.contentHtml == contentHtml)&&(identical(other.category, category) || other.category == category)&&(identical(other.coverImageUrl, coverImageUrl) || other.coverImageUrl == coverImageUrl)&&(identical(other.readingTimeMinutes, readingTimeMinutes) || other.readingTimeMinutes == readingTimeMinutes)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,slug,summary,htmlContent,contentHtml,category,coverImageUrl,readingTimeMinutes,isPublished,createdAt,updatedAt);

@override
String toString() {
  return 'ContentResponse(id: $id, title: $title, slug: $slug, summary: $summary, htmlContent: $htmlContent, contentHtml: $contentHtml, category: $category, coverImageUrl: $coverImageUrl, readingTimeMinutes: $readingTimeMinutes, isPublished: $isPublished, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ContentResponseCopyWith<$Res> implements $ContentResponseCopyWith<$Res> {
  factory _$ContentResponseCopyWith(_ContentResponse value, $Res Function(_ContentResponse) _then) = __$ContentResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'title') String title,@JsonKey(name: 'slug') String slug,@JsonKey(name: 'summary') String? summary,@JsonKey(name: 'htmlContent') String? htmlContent,@JsonKey(name: 'contentHtml') String? contentHtml,@JsonKey(name: 'category') String? category,@JsonKey(name: 'coverImageUrl') String? coverImageUrl,@JsonKey(name: 'readingTimeMinutes') int readingTimeMinutes,@JsonKey(name: 'isPublished') bool isPublished,@JsonKey(name: 'createdAt') String? createdAt,@JsonKey(name: 'updatedAt') String? updatedAt
});




}
/// @nodoc
class __$ContentResponseCopyWithImpl<$Res>
    implements _$ContentResponseCopyWith<$Res> {
  __$ContentResponseCopyWithImpl(this._self, this._then);

  final _ContentResponse _self;
  final $Res Function(_ContentResponse) _then;

/// Create a copy of ContentResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? slug = null,Object? summary = freezed,Object? htmlContent = freezed,Object? contentHtml = freezed,Object? category = freezed,Object? coverImageUrl = freezed,Object? readingTimeMinutes = null,Object? isPublished = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_ContentResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,htmlContent: freezed == htmlContent ? _self.htmlContent : htmlContent // ignore: cast_nullable_to_non_nullable
as String?,contentHtml: freezed == contentHtml ? _self.contentHtml : contentHtml // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,coverImageUrl: freezed == coverImageUrl ? _self.coverImageUrl : coverImageUrl // ignore: cast_nullable_to_non_nullable
as String?,readingTimeMinutes: null == readingTimeMinutes ? _self.readingTimeMinutes : readingTimeMinutes // ignore: cast_nullable_to_non_nullable
as int,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
