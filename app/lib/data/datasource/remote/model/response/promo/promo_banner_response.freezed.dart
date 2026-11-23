// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promo_banner_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PromoBannerResponse {

@JsonKey(name: 'id') String get id;@JsonKey(name: 'title') String get title;@JsonKey(name: 'subtitle') String? get subtitle;@JsonKey(name: 'imageUrl') String get imageUrl;@JsonKey(name: 'linkUrl') String? get linkUrl;@JsonKey(name: 'actionUrl') String? get actionUrl;@JsonKey(name: 'position') String get position;@JsonKey(name: 'isActive') bool get isActive;@JsonKey(name: 'order') int? get order;@JsonKey(name: 'displayOrder') int? get displayOrder;
/// Create a copy of PromoBannerResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoBannerResponseCopyWith<PromoBannerResponse> get copyWith => _$PromoBannerResponseCopyWithImpl<PromoBannerResponse>(this as PromoBannerResponse, _$identity);

  /// Serializes this PromoBannerResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoBannerResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.linkUrl, linkUrl) || other.linkUrl == linkUrl)&&(identical(other.actionUrl, actionUrl) || other.actionUrl == actionUrl)&&(identical(other.position, position) || other.position == position)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.order, order) || other.order == order)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,imageUrl,linkUrl,actionUrl,position,isActive,order,displayOrder);

@override
String toString() {
  return 'PromoBannerResponse(id: $id, title: $title, subtitle: $subtitle, imageUrl: $imageUrl, linkUrl: $linkUrl, actionUrl: $actionUrl, position: $position, isActive: $isActive, order: $order, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class $PromoBannerResponseCopyWith<$Res>  {
  factory $PromoBannerResponseCopyWith(PromoBannerResponse value, $Res Function(PromoBannerResponse) _then) = _$PromoBannerResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'title') String title,@JsonKey(name: 'subtitle') String? subtitle,@JsonKey(name: 'imageUrl') String imageUrl,@JsonKey(name: 'linkUrl') String? linkUrl,@JsonKey(name: 'actionUrl') String? actionUrl,@JsonKey(name: 'position') String position,@JsonKey(name: 'isActive') bool isActive,@JsonKey(name: 'order') int? order,@JsonKey(name: 'displayOrder') int? displayOrder
});




}
/// @nodoc
class _$PromoBannerResponseCopyWithImpl<$Res>
    implements $PromoBannerResponseCopyWith<$Res> {
  _$PromoBannerResponseCopyWithImpl(this._self, this._then);

  final PromoBannerResponse _self;
  final $Res Function(PromoBannerResponse) _then;

/// Create a copy of PromoBannerResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? imageUrl = null,Object? linkUrl = freezed,Object? actionUrl = freezed,Object? position = null,Object? isActive = null,Object? order = freezed,Object? displayOrder = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,linkUrl: freezed == linkUrl ? _self.linkUrl : linkUrl // ignore: cast_nullable_to_non_nullable
as String?,actionUrl: freezed == actionUrl ? _self.actionUrl : actionUrl // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int?,displayOrder: freezed == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoBannerResponse].
extension PromoBannerResponsePatterns on PromoBannerResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoBannerResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoBannerResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoBannerResponse value)  $default,){
final _that = this;
switch (_that) {
case _PromoBannerResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoBannerResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PromoBannerResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'subtitle')  String? subtitle, @JsonKey(name: 'imageUrl')  String imageUrl, @JsonKey(name: 'linkUrl')  String? linkUrl, @JsonKey(name: 'actionUrl')  String? actionUrl, @JsonKey(name: 'position')  String position, @JsonKey(name: 'isActive')  bool isActive, @JsonKey(name: 'order')  int? order, @JsonKey(name: 'displayOrder')  int? displayOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoBannerResponse() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.imageUrl,_that.linkUrl,_that.actionUrl,_that.position,_that.isActive,_that.order,_that.displayOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'subtitle')  String? subtitle, @JsonKey(name: 'imageUrl')  String imageUrl, @JsonKey(name: 'linkUrl')  String? linkUrl, @JsonKey(name: 'actionUrl')  String? actionUrl, @JsonKey(name: 'position')  String position, @JsonKey(name: 'isActive')  bool isActive, @JsonKey(name: 'order')  int? order, @JsonKey(name: 'displayOrder')  int? displayOrder)  $default,) {final _that = this;
switch (_that) {
case _PromoBannerResponse():
return $default(_that.id,_that.title,_that.subtitle,_that.imageUrl,_that.linkUrl,_that.actionUrl,_that.position,_that.isActive,_that.order,_that.displayOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  String id, @JsonKey(name: 'title')  String title, @JsonKey(name: 'subtitle')  String? subtitle, @JsonKey(name: 'imageUrl')  String imageUrl, @JsonKey(name: 'linkUrl')  String? linkUrl, @JsonKey(name: 'actionUrl')  String? actionUrl, @JsonKey(name: 'position')  String position, @JsonKey(name: 'isActive')  bool isActive, @JsonKey(name: 'order')  int? order, @JsonKey(name: 'displayOrder')  int? displayOrder)?  $default,) {final _that = this;
switch (_that) {
case _PromoBannerResponse() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.imageUrl,_that.linkUrl,_that.actionUrl,_that.position,_that.isActive,_that.order,_that.displayOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromoBannerResponse implements PromoBannerResponse {
  const _PromoBannerResponse({@JsonKey(name: 'id') required this.id, @JsonKey(name: 'title') this.title = '', @JsonKey(name: 'subtitle') this.subtitle, @JsonKey(name: 'imageUrl') this.imageUrl = '', @JsonKey(name: 'linkUrl') this.linkUrl, @JsonKey(name: 'actionUrl') this.actionUrl, @JsonKey(name: 'position') this.position = 'HERO', @JsonKey(name: 'isActive') this.isActive = true, @JsonKey(name: 'order') this.order = 0, @JsonKey(name: 'displayOrder') this.displayOrder = 0});
  factory _PromoBannerResponse.fromJson(Map<String, dynamic> json) => _$PromoBannerResponseFromJson(json);

@override@JsonKey(name: 'id') final  String id;
@override@JsonKey(name: 'title') final  String title;
@override@JsonKey(name: 'subtitle') final  String? subtitle;
@override@JsonKey(name: 'imageUrl') final  String imageUrl;
@override@JsonKey(name: 'linkUrl') final  String? linkUrl;
@override@JsonKey(name: 'actionUrl') final  String? actionUrl;
@override@JsonKey(name: 'position') final  String position;
@override@JsonKey(name: 'isActive') final  bool isActive;
@override@JsonKey(name: 'order') final  int? order;
@override@JsonKey(name: 'displayOrder') final  int? displayOrder;

/// Create a copy of PromoBannerResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoBannerResponseCopyWith<_PromoBannerResponse> get copyWith => __$PromoBannerResponseCopyWithImpl<_PromoBannerResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoBannerResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoBannerResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.linkUrl, linkUrl) || other.linkUrl == linkUrl)&&(identical(other.actionUrl, actionUrl) || other.actionUrl == actionUrl)&&(identical(other.position, position) || other.position == position)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.order, order) || other.order == order)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,imageUrl,linkUrl,actionUrl,position,isActive,order,displayOrder);

@override
String toString() {
  return 'PromoBannerResponse(id: $id, title: $title, subtitle: $subtitle, imageUrl: $imageUrl, linkUrl: $linkUrl, actionUrl: $actionUrl, position: $position, isActive: $isActive, order: $order, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class _$PromoBannerResponseCopyWith<$Res> implements $PromoBannerResponseCopyWith<$Res> {
  factory _$PromoBannerResponseCopyWith(_PromoBannerResponse value, $Res Function(_PromoBannerResponse) _then) = __$PromoBannerResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') String id,@JsonKey(name: 'title') String title,@JsonKey(name: 'subtitle') String? subtitle,@JsonKey(name: 'imageUrl') String imageUrl,@JsonKey(name: 'linkUrl') String? linkUrl,@JsonKey(name: 'actionUrl') String? actionUrl,@JsonKey(name: 'position') String position,@JsonKey(name: 'isActive') bool isActive,@JsonKey(name: 'order') int? order,@JsonKey(name: 'displayOrder') int? displayOrder
});




}
/// @nodoc
class __$PromoBannerResponseCopyWithImpl<$Res>
    implements _$PromoBannerResponseCopyWith<$Res> {
  __$PromoBannerResponseCopyWithImpl(this._self, this._then);

  final _PromoBannerResponse _self;
  final $Res Function(_PromoBannerResponse) _then;

/// Create a copy of PromoBannerResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? imageUrl = null,Object? linkUrl = freezed,Object? actionUrl = freezed,Object? position = null,Object? isActive = null,Object? order = freezed,Object? displayOrder = freezed,}) {
  return _then(_PromoBannerResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,linkUrl: freezed == linkUrl ? _self.linkUrl : linkUrl // ignore: cast_nullable_to_non_nullable
as String?,actionUrl: freezed == actionUrl ? _self.actionUrl : actionUrl // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int?,displayOrder: freezed == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
