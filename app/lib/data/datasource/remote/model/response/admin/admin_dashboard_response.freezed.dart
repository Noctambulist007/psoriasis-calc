// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_dashboard_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminDashboardResponse {

@JsonKey(name: 'totalUsers') int get totalUsers;@JsonKey(name: 'totalPatients') int get totalPatients;@JsonKey(name: 'totalAssessments') int get totalAssessments;@JsonKey(name: 'totalReports') int get totalReports;@JsonKey(name: 'guestSessionsCount') int get guestSessionsCount;@JsonKey(name: 'averagePasiScore') double get averagePasiScore;@JsonKey(name: 'averageBsaScore') double get averageBsaScore;@JsonKey(name: 'topComorbidities') Map<String, dynamic>? get topComorbidities;
/// Create a copy of AdminDashboardResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDashboardResponseCopyWith<AdminDashboardResponse> get copyWith => _$AdminDashboardResponseCopyWithImpl<AdminDashboardResponse>(this as AdminDashboardResponse, _$identity);

  /// Serializes this AdminDashboardResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboardResponse&&(identical(other.totalUsers, totalUsers) || other.totalUsers == totalUsers)&&(identical(other.totalPatients, totalPatients) || other.totalPatients == totalPatients)&&(identical(other.totalAssessments, totalAssessments) || other.totalAssessments == totalAssessments)&&(identical(other.totalReports, totalReports) || other.totalReports == totalReports)&&(identical(other.guestSessionsCount, guestSessionsCount) || other.guestSessionsCount == guestSessionsCount)&&(identical(other.averagePasiScore, averagePasiScore) || other.averagePasiScore == averagePasiScore)&&(identical(other.averageBsaScore, averageBsaScore) || other.averageBsaScore == averageBsaScore)&&const DeepCollectionEquality().equals(other.topComorbidities, topComorbidities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalUsers,totalPatients,totalAssessments,totalReports,guestSessionsCount,averagePasiScore,averageBsaScore,const DeepCollectionEquality().hash(topComorbidities));

@override
String toString() {
  return 'AdminDashboardResponse(totalUsers: $totalUsers, totalPatients: $totalPatients, totalAssessments: $totalAssessments, totalReports: $totalReports, guestSessionsCount: $guestSessionsCount, averagePasiScore: $averagePasiScore, averageBsaScore: $averageBsaScore, topComorbidities: $topComorbidities)';
}


}

/// @nodoc
abstract mixin class $AdminDashboardResponseCopyWith<$Res>  {
  factory $AdminDashboardResponseCopyWith(AdminDashboardResponse value, $Res Function(AdminDashboardResponse) _then) = _$AdminDashboardResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'totalUsers') int totalUsers,@JsonKey(name: 'totalPatients') int totalPatients,@JsonKey(name: 'totalAssessments') int totalAssessments,@JsonKey(name: 'totalReports') int totalReports,@JsonKey(name: 'guestSessionsCount') int guestSessionsCount,@JsonKey(name: 'averagePasiScore') double averagePasiScore,@JsonKey(name: 'averageBsaScore') double averageBsaScore,@JsonKey(name: 'topComorbidities') Map<String, dynamic>? topComorbidities
});




}
/// @nodoc
class _$AdminDashboardResponseCopyWithImpl<$Res>
    implements $AdminDashboardResponseCopyWith<$Res> {
  _$AdminDashboardResponseCopyWithImpl(this._self, this._then);

  final AdminDashboardResponse _self;
  final $Res Function(AdminDashboardResponse) _then;

/// Create a copy of AdminDashboardResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalUsers = null,Object? totalPatients = null,Object? totalAssessments = null,Object? totalReports = null,Object? guestSessionsCount = null,Object? averagePasiScore = null,Object? averageBsaScore = null,Object? topComorbidities = freezed,}) {
  return _then(_self.copyWith(
totalUsers: null == totalUsers ? _self.totalUsers : totalUsers // ignore: cast_nullable_to_non_nullable
as int,totalPatients: null == totalPatients ? _self.totalPatients : totalPatients // ignore: cast_nullable_to_non_nullable
as int,totalAssessments: null == totalAssessments ? _self.totalAssessments : totalAssessments // ignore: cast_nullable_to_non_nullable
as int,totalReports: null == totalReports ? _self.totalReports : totalReports // ignore: cast_nullable_to_non_nullable
as int,guestSessionsCount: null == guestSessionsCount ? _self.guestSessionsCount : guestSessionsCount // ignore: cast_nullable_to_non_nullable
as int,averagePasiScore: null == averagePasiScore ? _self.averagePasiScore : averagePasiScore // ignore: cast_nullable_to_non_nullable
as double,averageBsaScore: null == averageBsaScore ? _self.averageBsaScore : averageBsaScore // ignore: cast_nullable_to_non_nullable
as double,topComorbidities: freezed == topComorbidities ? _self.topComorbidities : topComorbidities // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminDashboardResponse].
extension AdminDashboardResponsePatterns on AdminDashboardResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDashboardResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDashboardResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDashboardResponse value)  $default,){
final _that = this;
switch (_that) {
case _AdminDashboardResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDashboardResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDashboardResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'totalUsers')  int totalUsers, @JsonKey(name: 'totalPatients')  int totalPatients, @JsonKey(name: 'totalAssessments')  int totalAssessments, @JsonKey(name: 'totalReports')  int totalReports, @JsonKey(name: 'guestSessionsCount')  int guestSessionsCount, @JsonKey(name: 'averagePasiScore')  double averagePasiScore, @JsonKey(name: 'averageBsaScore')  double averageBsaScore, @JsonKey(name: 'topComorbidities')  Map<String, dynamic>? topComorbidities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDashboardResponse() when $default != null:
return $default(_that.totalUsers,_that.totalPatients,_that.totalAssessments,_that.totalReports,_that.guestSessionsCount,_that.averagePasiScore,_that.averageBsaScore,_that.topComorbidities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'totalUsers')  int totalUsers, @JsonKey(name: 'totalPatients')  int totalPatients, @JsonKey(name: 'totalAssessments')  int totalAssessments, @JsonKey(name: 'totalReports')  int totalReports, @JsonKey(name: 'guestSessionsCount')  int guestSessionsCount, @JsonKey(name: 'averagePasiScore')  double averagePasiScore, @JsonKey(name: 'averageBsaScore')  double averageBsaScore, @JsonKey(name: 'topComorbidities')  Map<String, dynamic>? topComorbidities)  $default,) {final _that = this;
switch (_that) {
case _AdminDashboardResponse():
return $default(_that.totalUsers,_that.totalPatients,_that.totalAssessments,_that.totalReports,_that.guestSessionsCount,_that.averagePasiScore,_that.averageBsaScore,_that.topComorbidities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'totalUsers')  int totalUsers, @JsonKey(name: 'totalPatients')  int totalPatients, @JsonKey(name: 'totalAssessments')  int totalAssessments, @JsonKey(name: 'totalReports')  int totalReports, @JsonKey(name: 'guestSessionsCount')  int guestSessionsCount, @JsonKey(name: 'averagePasiScore')  double averagePasiScore, @JsonKey(name: 'averageBsaScore')  double averageBsaScore, @JsonKey(name: 'topComorbidities')  Map<String, dynamic>? topComorbidities)?  $default,) {final _that = this;
switch (_that) {
case _AdminDashboardResponse() when $default != null:
return $default(_that.totalUsers,_that.totalPatients,_that.totalAssessments,_that.totalReports,_that.guestSessionsCount,_that.averagePasiScore,_that.averageBsaScore,_that.topComorbidities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminDashboardResponse implements AdminDashboardResponse {
  const _AdminDashboardResponse({@JsonKey(name: 'totalUsers') this.totalUsers = 0, @JsonKey(name: 'totalPatients') this.totalPatients = 0, @JsonKey(name: 'totalAssessments') this.totalAssessments = 0, @JsonKey(name: 'totalReports') this.totalReports = 0, @JsonKey(name: 'guestSessionsCount') this.guestSessionsCount = 0, @JsonKey(name: 'averagePasiScore') this.averagePasiScore = 0.0, @JsonKey(name: 'averageBsaScore') this.averageBsaScore = 0.0, @JsonKey(name: 'topComorbidities') final  Map<String, dynamic>? topComorbidities}): _topComorbidities = topComorbidities;
  factory _AdminDashboardResponse.fromJson(Map<String, dynamic> json) => _$AdminDashboardResponseFromJson(json);

@override@JsonKey(name: 'totalUsers') final  int totalUsers;
@override@JsonKey(name: 'totalPatients') final  int totalPatients;
@override@JsonKey(name: 'totalAssessments') final  int totalAssessments;
@override@JsonKey(name: 'totalReports') final  int totalReports;
@override@JsonKey(name: 'guestSessionsCount') final  int guestSessionsCount;
@override@JsonKey(name: 'averagePasiScore') final  double averagePasiScore;
@override@JsonKey(name: 'averageBsaScore') final  double averageBsaScore;
 final  Map<String, dynamic>? _topComorbidities;
@override@JsonKey(name: 'topComorbidities') Map<String, dynamic>? get topComorbidities {
  final value = _topComorbidities;
  if (value == null) return null;
  if (_topComorbidities is EqualUnmodifiableMapView) return _topComorbidities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of AdminDashboardResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDashboardResponseCopyWith<_AdminDashboardResponse> get copyWith => __$AdminDashboardResponseCopyWithImpl<_AdminDashboardResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminDashboardResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDashboardResponse&&(identical(other.totalUsers, totalUsers) || other.totalUsers == totalUsers)&&(identical(other.totalPatients, totalPatients) || other.totalPatients == totalPatients)&&(identical(other.totalAssessments, totalAssessments) || other.totalAssessments == totalAssessments)&&(identical(other.totalReports, totalReports) || other.totalReports == totalReports)&&(identical(other.guestSessionsCount, guestSessionsCount) || other.guestSessionsCount == guestSessionsCount)&&(identical(other.averagePasiScore, averagePasiScore) || other.averagePasiScore == averagePasiScore)&&(identical(other.averageBsaScore, averageBsaScore) || other.averageBsaScore == averageBsaScore)&&const DeepCollectionEquality().equals(other._topComorbidities, _topComorbidities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalUsers,totalPatients,totalAssessments,totalReports,guestSessionsCount,averagePasiScore,averageBsaScore,const DeepCollectionEquality().hash(_topComorbidities));

@override
String toString() {
  return 'AdminDashboardResponse(totalUsers: $totalUsers, totalPatients: $totalPatients, totalAssessments: $totalAssessments, totalReports: $totalReports, guestSessionsCount: $guestSessionsCount, averagePasiScore: $averagePasiScore, averageBsaScore: $averageBsaScore, topComorbidities: $topComorbidities)';
}


}

/// @nodoc
abstract mixin class _$AdminDashboardResponseCopyWith<$Res> implements $AdminDashboardResponseCopyWith<$Res> {
  factory _$AdminDashboardResponseCopyWith(_AdminDashboardResponse value, $Res Function(_AdminDashboardResponse) _then) = __$AdminDashboardResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'totalUsers') int totalUsers,@JsonKey(name: 'totalPatients') int totalPatients,@JsonKey(name: 'totalAssessments') int totalAssessments,@JsonKey(name: 'totalReports') int totalReports,@JsonKey(name: 'guestSessionsCount') int guestSessionsCount,@JsonKey(name: 'averagePasiScore') double averagePasiScore,@JsonKey(name: 'averageBsaScore') double averageBsaScore,@JsonKey(name: 'topComorbidities') Map<String, dynamic>? topComorbidities
});




}
/// @nodoc
class __$AdminDashboardResponseCopyWithImpl<$Res>
    implements _$AdminDashboardResponseCopyWith<$Res> {
  __$AdminDashboardResponseCopyWithImpl(this._self, this._then);

  final _AdminDashboardResponse _self;
  final $Res Function(_AdminDashboardResponse) _then;

/// Create a copy of AdminDashboardResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalUsers = null,Object? totalPatients = null,Object? totalAssessments = null,Object? totalReports = null,Object? guestSessionsCount = null,Object? averagePasiScore = null,Object? averageBsaScore = null,Object? topComorbidities = freezed,}) {
  return _then(_AdminDashboardResponse(
totalUsers: null == totalUsers ? _self.totalUsers : totalUsers // ignore: cast_nullable_to_non_nullable
as int,totalPatients: null == totalPatients ? _self.totalPatients : totalPatients // ignore: cast_nullable_to_non_nullable
as int,totalAssessments: null == totalAssessments ? _self.totalAssessments : totalAssessments // ignore: cast_nullable_to_non_nullable
as int,totalReports: null == totalReports ? _self.totalReports : totalReports // ignore: cast_nullable_to_non_nullable
as int,guestSessionsCount: null == guestSessionsCount ? _self.guestSessionsCount : guestSessionsCount // ignore: cast_nullable_to_non_nullable
as int,averagePasiScore: null == averagePasiScore ? _self.averagePasiScore : averagePasiScore // ignore: cast_nullable_to_non_nullable
as double,averageBsaScore: null == averageBsaScore ? _self.averageBsaScore : averageBsaScore // ignore: cast_nullable_to_non_nullable
as double,topComorbidities: freezed == topComorbidities ? _self._topComorbidities : topComorbidities // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
