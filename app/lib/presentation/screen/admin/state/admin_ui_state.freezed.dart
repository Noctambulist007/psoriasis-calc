// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_ui_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminUiState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminUiState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminUiState()';
}


}

/// @nodoc
class $AdminUiStateCopyWith<$Res>  {
$AdminUiStateCopyWith(AdminUiState _, $Res Function(AdminUiState) __);
}


/// Adds pattern-matching-related methods to [AdminUiState].
extension AdminUiStatePatterns on AdminUiState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UnauthenticatedState value)?  unauthenticated,TResult Function( LoadingState value)?  loading,TResult Function( AuthenticatedState value)?  authenticated,TResult Function( ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UnauthenticatedState() when unauthenticated != null:
return unauthenticated(_that);case LoadingState() when loading != null:
return loading(_that);case AuthenticatedState() when authenticated != null:
return authenticated(_that);case ErrorState() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UnauthenticatedState value)  unauthenticated,required TResult Function( LoadingState value)  loading,required TResult Function( AuthenticatedState value)  authenticated,required TResult Function( ErrorState value)  error,}){
final _that = this;
switch (_that) {
case UnauthenticatedState():
return unauthenticated(_that);case LoadingState():
return loading(_that);case AuthenticatedState():
return authenticated(_that);case ErrorState():
return error(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UnauthenticatedState value)?  unauthenticated,TResult? Function( LoadingState value)?  loading,TResult? Function( AuthenticatedState value)?  authenticated,TResult? Function( ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case UnauthenticatedState() when unauthenticated != null:
return unauthenticated(_that);case LoadingState() when loading != null:
return loading(_that);case AuthenticatedState() when authenticated != null:
return authenticated(_that);case ErrorState() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unauthenticated,TResult Function()?  loading,TResult Function( UserSession session,  AdminDashboardStats stats,  List<Patient> patients,  List<AssessmentRecord> assessments)?  authenticated,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UnauthenticatedState() when unauthenticated != null:
return unauthenticated();case LoadingState() when loading != null:
return loading();case AuthenticatedState() when authenticated != null:
return authenticated(_that.session,_that.stats,_that.patients,_that.assessments);case ErrorState() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unauthenticated,required TResult Function()  loading,required TResult Function( UserSession session,  AdminDashboardStats stats,  List<Patient> patients,  List<AssessmentRecord> assessments)  authenticated,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case UnauthenticatedState():
return unauthenticated();case LoadingState():
return loading();case AuthenticatedState():
return authenticated(_that.session,_that.stats,_that.patients,_that.assessments);case ErrorState():
return error(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unauthenticated,TResult? Function()?  loading,TResult? Function( UserSession session,  AdminDashboardStats stats,  List<Patient> patients,  List<AssessmentRecord> assessments)?  authenticated,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case UnauthenticatedState() when unauthenticated != null:
return unauthenticated();case LoadingState() when loading != null:
return loading();case AuthenticatedState() when authenticated != null:
return authenticated(_that.session,_that.stats,_that.patients,_that.assessments);case ErrorState() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class UnauthenticatedState implements AdminUiState {
  const UnauthenticatedState();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnauthenticatedState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminUiState.unauthenticated()';
}


}




/// @nodoc


class LoadingState implements AdminUiState {
  const LoadingState();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminUiState.loading()';
}


}




/// @nodoc


class AuthenticatedState implements AdminUiState {
  const AuthenticatedState({required this.session, required this.stats, required final  List<Patient> patients, required final  List<AssessmentRecord> assessments}): _patients = patients,_assessments = assessments;
  

 final  UserSession session;
 final  AdminDashboardStats stats;
 final  List<Patient> _patients;
 List<Patient> get patients {
  if (_patients is EqualUnmodifiableListView) return _patients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_patients);
}

 final  List<AssessmentRecord> _assessments;
 List<AssessmentRecord> get assessments {
  if (_assessments is EqualUnmodifiableListView) return _assessments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assessments);
}


/// Create a copy of AdminUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatedStateCopyWith<AuthenticatedState> get copyWith => _$AuthenticatedStateCopyWithImpl<AuthenticatedState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatedState&&(identical(other.session, session) || other.session == session)&&(identical(other.stats, stats) || other.stats == stats)&&const DeepCollectionEquality().equals(other._patients, _patients)&&const DeepCollectionEquality().equals(other._assessments, _assessments));
}


@override
int get hashCode => Object.hash(runtimeType,session,stats,const DeepCollectionEquality().hash(_patients),const DeepCollectionEquality().hash(_assessments));

@override
String toString() {
  return 'AdminUiState.authenticated(session: $session, stats: $stats, patients: $patients, assessments: $assessments)';
}


}

/// @nodoc
abstract mixin class $AuthenticatedStateCopyWith<$Res> implements $AdminUiStateCopyWith<$Res> {
  factory $AuthenticatedStateCopyWith(AuthenticatedState value, $Res Function(AuthenticatedState) _then) = _$AuthenticatedStateCopyWithImpl;
@useResult
$Res call({
 UserSession session, AdminDashboardStats stats, List<Patient> patients, List<AssessmentRecord> assessments
});




}
/// @nodoc
class _$AuthenticatedStateCopyWithImpl<$Res>
    implements $AuthenticatedStateCopyWith<$Res> {
  _$AuthenticatedStateCopyWithImpl(this._self, this._then);

  final AuthenticatedState _self;
  final $Res Function(AuthenticatedState) _then;

/// Create a copy of AdminUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = null,Object? stats = null,Object? patients = null,Object? assessments = null,}) {
  return _then(AuthenticatedState(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as UserSession,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as AdminDashboardStats,patients: null == patients ? _self._patients : patients // ignore: cast_nullable_to_non_nullable
as List<Patient>,assessments: null == assessments ? _self._assessments : assessments // ignore: cast_nullable_to_non_nullable
as List<AssessmentRecord>,
  ));
}


}

/// @nodoc


class ErrorState implements AdminUiState {
  const ErrorState(this.message);
  

 final  String message;

/// Create a copy of AdminUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ErrorStateCopyWith<ErrorState> get copyWith => _$ErrorStateCopyWithImpl<ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ErrorState&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'AdminUiState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ErrorStateCopyWith<$Res> implements $AdminUiStateCopyWith<$Res> {
  factory $ErrorStateCopyWith(ErrorState value, $Res Function(ErrorState) _then) = _$ErrorStateCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ErrorStateCopyWithImpl<$Res>
    implements $ErrorStateCopyWith<$Res> {
  _$ErrorStateCopyWithImpl(this._self, this._then);

  final ErrorState _self;
  final $Res Function(ErrorState) _then;

/// Create a copy of AdminUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ErrorState(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
