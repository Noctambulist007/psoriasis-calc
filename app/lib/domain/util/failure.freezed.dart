// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {

 String get message;
/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureCopyWith<Failure> get copyWith => _$FailureCopyWithImpl<Failure>(this as Failure, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $FailureCopyWith<$Res>  {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) _then) = _$FailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$FailureCopyWithImpl<$Res>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._self, this._then);

  final Failure _self;
  final $Res Function(Failure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,}) {
  return _then(_self.copyWith(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ConnectionTimeoutException value)?  connectionTimeoutException,TResult Function( SocketException value)?  socketException,TResult Function( ServerException value)?  serverException,TResult Function( SerializationException value)?  serializationException,TResult Function( UnauthorizedException value)?  unauthorizedException,TResult Function( UnknownException value)?  unknownException,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ConnectionTimeoutException() when connectionTimeoutException != null:
return connectionTimeoutException(_that);case SocketException() when socketException != null:
return socketException(_that);case ServerException() when serverException != null:
return serverException(_that);case SerializationException() when serializationException != null:
return serializationException(_that);case UnauthorizedException() when unauthorizedException != null:
return unauthorizedException(_that);case UnknownException() when unknownException != null:
return unknownException(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ConnectionTimeoutException value)  connectionTimeoutException,required TResult Function( SocketException value)  socketException,required TResult Function( ServerException value)  serverException,required TResult Function( SerializationException value)  serializationException,required TResult Function( UnauthorizedException value)  unauthorizedException,required TResult Function( UnknownException value)  unknownException,}){
final _that = this;
switch (_that) {
case ConnectionTimeoutException():
return connectionTimeoutException(_that);case SocketException():
return socketException(_that);case ServerException():
return serverException(_that);case SerializationException():
return serializationException(_that);case UnauthorizedException():
return unauthorizedException(_that);case UnknownException():
return unknownException(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ConnectionTimeoutException value)?  connectionTimeoutException,TResult? Function( SocketException value)?  socketException,TResult? Function( ServerException value)?  serverException,TResult? Function( SerializationException value)?  serializationException,TResult? Function( UnauthorizedException value)?  unauthorizedException,TResult? Function( UnknownException value)?  unknownException,}){
final _that = this;
switch (_that) {
case ConnectionTimeoutException() when connectionTimeoutException != null:
return connectionTimeoutException(_that);case SocketException() when socketException != null:
return socketException(_that);case ServerException() when serverException != null:
return serverException(_that);case SerializationException() when serializationException != null:
return serializationException(_that);case UnauthorizedException() when unauthorizedException != null:
return unauthorizedException(_that);case UnknownException() when unknownException != null:
return unknownException(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String message)?  connectionTimeoutException,TResult Function( String message)?  socketException,TResult Function( String message,  int statusCode,  dynamic data)?  serverException,TResult Function( String message)?  serializationException,TResult Function( String message)?  unauthorizedException,TResult Function( String message)?  unknownException,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ConnectionTimeoutException() when connectionTimeoutException != null:
return connectionTimeoutException(_that.message);case SocketException() when socketException != null:
return socketException(_that.message);case ServerException() when serverException != null:
return serverException(_that.message,_that.statusCode,_that.data);case SerializationException() when serializationException != null:
return serializationException(_that.message);case UnauthorizedException() when unauthorizedException != null:
return unauthorizedException(_that.message);case UnknownException() when unknownException != null:
return unknownException(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String message)  connectionTimeoutException,required TResult Function( String message)  socketException,required TResult Function( String message,  int statusCode,  dynamic data)  serverException,required TResult Function( String message)  serializationException,required TResult Function( String message)  unauthorizedException,required TResult Function( String message)  unknownException,}) {final _that = this;
switch (_that) {
case ConnectionTimeoutException():
return connectionTimeoutException(_that.message);case SocketException():
return socketException(_that.message);case ServerException():
return serverException(_that.message,_that.statusCode,_that.data);case SerializationException():
return serializationException(_that.message);case UnauthorizedException():
return unauthorizedException(_that.message);case UnknownException():
return unknownException(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String message)?  connectionTimeoutException,TResult? Function( String message)?  socketException,TResult? Function( String message,  int statusCode,  dynamic data)?  serverException,TResult? Function( String message)?  serializationException,TResult? Function( String message)?  unauthorizedException,TResult? Function( String message)?  unknownException,}) {final _that = this;
switch (_that) {
case ConnectionTimeoutException() when connectionTimeoutException != null:
return connectionTimeoutException(_that.message);case SocketException() when socketException != null:
return socketException(_that.message);case ServerException() when serverException != null:
return serverException(_that.message,_that.statusCode,_that.data);case SerializationException() when serializationException != null:
return serializationException(_that.message);case UnauthorizedException() when unauthorizedException != null:
return unauthorizedException(_that.message);case UnknownException() when unknownException != null:
return unknownException(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ConnectionTimeoutException extends Failure {
  const ConnectionTimeoutException({required this.message}): super._();
  

@override final  String message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectionTimeoutExceptionCopyWith<ConnectionTimeoutException> get copyWith => _$ConnectionTimeoutExceptionCopyWithImpl<ConnectionTimeoutException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectionTimeoutException&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure.connectionTimeoutException(message: $message)';
}


}

/// @nodoc
abstract mixin class $ConnectionTimeoutExceptionCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ConnectionTimeoutExceptionCopyWith(ConnectionTimeoutException value, $Res Function(ConnectionTimeoutException) _then) = _$ConnectionTimeoutExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ConnectionTimeoutExceptionCopyWithImpl<$Res>
    implements $ConnectionTimeoutExceptionCopyWith<$Res> {
  _$ConnectionTimeoutExceptionCopyWithImpl(this._self, this._then);

  final ConnectionTimeoutException _self;
  final $Res Function(ConnectionTimeoutException) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ConnectionTimeoutException(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SocketException extends Failure {
  const SocketException({required this.message}): super._();
  

@override final  String message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocketExceptionCopyWith<SocketException> get copyWith => _$SocketExceptionCopyWithImpl<SocketException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocketException&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure.socketException(message: $message)';
}


}

/// @nodoc
abstract mixin class $SocketExceptionCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $SocketExceptionCopyWith(SocketException value, $Res Function(SocketException) _then) = _$SocketExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SocketExceptionCopyWithImpl<$Res>
    implements $SocketExceptionCopyWith<$Res> {
  _$SocketExceptionCopyWithImpl(this._self, this._then);

  final SocketException _self;
  final $Res Function(SocketException) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SocketException(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ServerException extends Failure {
  const ServerException({required this.message, required this.statusCode, this.data}): super._();
  

@override final  String message;
 final  int statusCode;
 final  dynamic data;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerExceptionCopyWith<ServerException> get copyWith => _$ServerExceptionCopyWithImpl<ServerException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerException&&(identical(other.message, message) || other.message == message)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&const DeepCollectionEquality().equals(other.data, data));
}


@override
int get hashCode => Object.hash(runtimeType,message,statusCode,const DeepCollectionEquality().hash(data));

@override
String toString() {
  return 'Failure.serverException(message: $message, statusCode: $statusCode, data: $data)';
}


}

/// @nodoc
abstract mixin class $ServerExceptionCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ServerExceptionCopyWith(ServerException value, $Res Function(ServerException) _then) = _$ServerExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message, int statusCode, dynamic data
});




}
/// @nodoc
class _$ServerExceptionCopyWithImpl<$Res>
    implements $ServerExceptionCopyWith<$Res> {
  _$ServerExceptionCopyWithImpl(this._self, this._then);

  final ServerException _self;
  final $Res Function(ServerException) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? statusCode = null,Object? data = freezed,}) {
  return _then(ServerException(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,statusCode: null == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}


}

/// @nodoc


class SerializationException extends Failure {
  const SerializationException({required this.message}): super._();
  

@override final  String message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SerializationExceptionCopyWith<SerializationException> get copyWith => _$SerializationExceptionCopyWithImpl<SerializationException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SerializationException&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure.serializationException(message: $message)';
}


}

/// @nodoc
abstract mixin class $SerializationExceptionCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $SerializationExceptionCopyWith(SerializationException value, $Res Function(SerializationException) _then) = _$SerializationExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SerializationExceptionCopyWithImpl<$Res>
    implements $SerializationExceptionCopyWith<$Res> {
  _$SerializationExceptionCopyWithImpl(this._self, this._then);

  final SerializationException _self;
  final $Res Function(SerializationException) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SerializationException(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UnauthorizedException extends Failure {
  const UnauthorizedException({required this.message}): super._();
  

@override final  String message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnauthorizedExceptionCopyWith<UnauthorizedException> get copyWith => _$UnauthorizedExceptionCopyWithImpl<UnauthorizedException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnauthorizedException&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure.unauthorizedException(message: $message)';
}


}

/// @nodoc
abstract mixin class $UnauthorizedExceptionCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnauthorizedExceptionCopyWith(UnauthorizedException value, $Res Function(UnauthorizedException) _then) = _$UnauthorizedExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UnauthorizedExceptionCopyWithImpl<$Res>
    implements $UnauthorizedExceptionCopyWith<$Res> {
  _$UnauthorizedExceptionCopyWithImpl(this._self, this._then);

  final UnauthorizedException _self;
  final $Res Function(UnauthorizedException) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(UnauthorizedException(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UnknownException extends Failure {
  const UnknownException({required this.message}): super._();
  

@override final  String message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownExceptionCopyWith<UnknownException> get copyWith => _$UnknownExceptionCopyWithImpl<UnknownException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownException&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure.unknownException(message: $message)';
}


}

/// @nodoc
abstract mixin class $UnknownExceptionCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnknownExceptionCopyWith(UnknownException value, $Res Function(UnknownException) _then) = _$UnknownExceptionCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UnknownExceptionCopyWithImpl<$Res>
    implements $UnknownExceptionCopyWith<$Res> {
  _$UnknownExceptionCopyWithImpl(this._self, this._then);

  final UnknownException _self;
  final $Res Function(UnknownException) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(UnknownException(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
