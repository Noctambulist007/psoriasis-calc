// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calculator_ui_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CalculatorUiState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalculatorUiState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CalculatorUiState()';
}


}

/// @nodoc
class $CalculatorUiStateCopyWith<$Res>  {
$CalculatorUiStateCopyWith(CalculatorUiState _, $Res Function(CalculatorUiState) __);
}


/// Adds pattern-matching-related methods to [CalculatorUiState].
extension CalculatorUiStatePatterns on CalculatorUiState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InitialState value)?  initial,TResult Function( EditingState value)?  editing,TResult Function( CalculatingState value)?  calculating,TResult Function( SuccessState value)?  success,TResult Function( ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InitialState() when initial != null:
return initial(_that);case EditingState() when editing != null:
return editing(_that);case CalculatingState() when calculating != null:
return calculating(_that);case SuccessState() when success != null:
return success(_that);case ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InitialState value)  initial,required TResult Function( EditingState value)  editing,required TResult Function( CalculatingState value)  calculating,required TResult Function( SuccessState value)  success,required TResult Function( ErrorState value)  error,}){
final _that = this;
switch (_that) {
case InitialState():
return initial(_that);case EditingState():
return editing(_that);case CalculatingState():
return calculating(_that);case SuccessState():
return success(_that);case ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InitialState value)?  initial,TResult? Function( EditingState value)?  editing,TResult? Function( CalculatingState value)?  calculating,TResult? Function( SuccessState value)?  success,TResult? Function( ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case InitialState() when initial != null:
return initial(_that);case EditingState() when editing != null:
return editing(_that);case CalculatingState() when calculating != null:
return calculating(_that);case SuccessState() when success != null:
return success(_that);case ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( int currentStep,  BsaInput bsaInput,  PasiInput pasiInput,  NapsiInput napsiInput,  List<ComorbidityItem> comorbidities,  List<ScoreImageItem> scoreImages,  Patient? selectedPatient,  String? patientName,  String? patientMobile,  String? patientGender,  String patientCategory,  String visitType,  List<String> previousTreatments,  double? weightKg,  double? heightCm,  int? sbp,  int? dbp,  bool saveToDb,  bool generatePdf)?  editing,TResult Function()?  calculating,TResult Function( AssessmentCalculationResult result)?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InitialState() when initial != null:
return initial();case EditingState() when editing != null:
return editing(_that.currentStep,_that.bsaInput,_that.pasiInput,_that.napsiInput,_that.comorbidities,_that.scoreImages,_that.selectedPatient,_that.patientName,_that.patientMobile,_that.patientGender,_that.patientCategory,_that.visitType,_that.previousTreatments,_that.weightKg,_that.heightCm,_that.sbp,_that.dbp,_that.saveToDb,_that.generatePdf);case CalculatingState() when calculating != null:
return calculating();case SuccessState() when success != null:
return success(_that.result);case ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( int currentStep,  BsaInput bsaInput,  PasiInput pasiInput,  NapsiInput napsiInput,  List<ComorbidityItem> comorbidities,  List<ScoreImageItem> scoreImages,  Patient? selectedPatient,  String? patientName,  String? patientMobile,  String? patientGender,  String patientCategory,  String visitType,  List<String> previousTreatments,  double? weightKg,  double? heightCm,  int? sbp,  int? dbp,  bool saveToDb,  bool generatePdf)  editing,required TResult Function()  calculating,required TResult Function( AssessmentCalculationResult result)  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case InitialState():
return initial();case EditingState():
return editing(_that.currentStep,_that.bsaInput,_that.pasiInput,_that.napsiInput,_that.comorbidities,_that.scoreImages,_that.selectedPatient,_that.patientName,_that.patientMobile,_that.patientGender,_that.patientCategory,_that.visitType,_that.previousTreatments,_that.weightKg,_that.heightCm,_that.sbp,_that.dbp,_that.saveToDb,_that.generatePdf);case CalculatingState():
return calculating();case SuccessState():
return success(_that.result);case ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( int currentStep,  BsaInput bsaInput,  PasiInput pasiInput,  NapsiInput napsiInput,  List<ComorbidityItem> comorbidities,  List<ScoreImageItem> scoreImages,  Patient? selectedPatient,  String? patientName,  String? patientMobile,  String? patientGender,  String patientCategory,  String visitType,  List<String> previousTreatments,  double? weightKg,  double? heightCm,  int? sbp,  int? dbp,  bool saveToDb,  bool generatePdf)?  editing,TResult? Function()?  calculating,TResult? Function( AssessmentCalculationResult result)?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case InitialState() when initial != null:
return initial();case EditingState() when editing != null:
return editing(_that.currentStep,_that.bsaInput,_that.pasiInput,_that.napsiInput,_that.comorbidities,_that.scoreImages,_that.selectedPatient,_that.patientName,_that.patientMobile,_that.patientGender,_that.patientCategory,_that.visitType,_that.previousTreatments,_that.weightKg,_that.heightCm,_that.sbp,_that.dbp,_that.saveToDb,_that.generatePdf);case CalculatingState() when calculating != null:
return calculating();case SuccessState() when success != null:
return success(_that.result);case ErrorState() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class InitialState implements CalculatorUiState {
  const InitialState();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InitialState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CalculatorUiState.initial()';
}


}




/// @nodoc


class EditingState implements CalculatorUiState {
  const EditingState({this.currentStep = 0, this.bsaInput = const BsaInput(), this.pasiInput = const PasiInput(), required this.napsiInput, final  List<ComorbidityItem> comorbidities = const [], final  List<ScoreImageItem> scoreImages = const [], this.selectedPatient, this.patientName, this.patientMobile, this.patientGender, this.patientCategory = 'Plaque Psoriasis', this.visitType = 'BASELINE', final  List<String> previousTreatments = const [], this.weightKg, this.heightCm, this.sbp, this.dbp, this.saveToDb = true, this.generatePdf = true}): _comorbidities = comorbidities,_scoreImages = scoreImages,_previousTreatments = previousTreatments;
  

@JsonKey() final  int currentStep;
// 0: Patient, 1: BSA, 2: PASI, 3: NAPSI, 4: Comorbidities
@JsonKey() final  BsaInput bsaInput;
@JsonKey() final  PasiInput pasiInput;
 final  NapsiInput napsiInput;
 final  List<ComorbidityItem> _comorbidities;
@JsonKey() List<ComorbidityItem> get comorbidities {
  if (_comorbidities is EqualUnmodifiableListView) return _comorbidities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_comorbidities);
}

 final  List<ScoreImageItem> _scoreImages;
@JsonKey() List<ScoreImageItem> get scoreImages {
  if (_scoreImages is EqualUnmodifiableListView) return _scoreImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scoreImages);
}

 final  Patient? selectedPatient;
 final  String? patientName;
 final  String? patientMobile;
 final  String? patientGender;
@JsonKey() final  String patientCategory;
@JsonKey() final  String visitType;
 final  List<String> _previousTreatments;
@JsonKey() List<String> get previousTreatments {
  if (_previousTreatments is EqualUnmodifiableListView) return _previousTreatments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_previousTreatments);
}

 final  double? weightKg;
 final  double? heightCm;
 final  int? sbp;
 final  int? dbp;
@JsonKey() final  bool saveToDb;
@JsonKey() final  bool generatePdf;

/// Create a copy of CalculatorUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditingStateCopyWith<EditingState> get copyWith => _$EditingStateCopyWithImpl<EditingState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditingState&&(identical(other.currentStep, currentStep) || other.currentStep == currentStep)&&(identical(other.bsaInput, bsaInput) || other.bsaInput == bsaInput)&&(identical(other.pasiInput, pasiInput) || other.pasiInput == pasiInput)&&(identical(other.napsiInput, napsiInput) || other.napsiInput == napsiInput)&&const DeepCollectionEquality().equals(other._comorbidities, _comorbidities)&&const DeepCollectionEquality().equals(other._scoreImages, _scoreImages)&&(identical(other.selectedPatient, selectedPatient) || other.selectedPatient == selectedPatient)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientMobile, patientMobile) || other.patientMobile == patientMobile)&&(identical(other.patientGender, patientGender) || other.patientGender == patientGender)&&(identical(other.patientCategory, patientCategory) || other.patientCategory == patientCategory)&&(identical(other.visitType, visitType) || other.visitType == visitType)&&const DeepCollectionEquality().equals(other._previousTreatments, _previousTreatments)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.sbp, sbp) || other.sbp == sbp)&&(identical(other.dbp, dbp) || other.dbp == dbp)&&(identical(other.saveToDb, saveToDb) || other.saveToDb == saveToDb)&&(identical(other.generatePdf, generatePdf) || other.generatePdf == generatePdf));
}


@override
int get hashCode => Object.hashAll([runtimeType,currentStep,bsaInput,pasiInput,napsiInput,const DeepCollectionEquality().hash(_comorbidities),const DeepCollectionEquality().hash(_scoreImages),selectedPatient,patientName,patientMobile,patientGender,patientCategory,visitType,const DeepCollectionEquality().hash(_previousTreatments),weightKg,heightCm,sbp,dbp,saveToDb,generatePdf]);

@override
String toString() {
  return 'CalculatorUiState.editing(currentStep: $currentStep, bsaInput: $bsaInput, pasiInput: $pasiInput, napsiInput: $napsiInput, comorbidities: $comorbidities, scoreImages: $scoreImages, selectedPatient: $selectedPatient, patientName: $patientName, patientMobile: $patientMobile, patientGender: $patientGender, patientCategory: $patientCategory, visitType: $visitType, previousTreatments: $previousTreatments, weightKg: $weightKg, heightCm: $heightCm, sbp: $sbp, dbp: $dbp, saveToDb: $saveToDb, generatePdf: $generatePdf)';
}


}

/// @nodoc
abstract mixin class $EditingStateCopyWith<$Res> implements $CalculatorUiStateCopyWith<$Res> {
  factory $EditingStateCopyWith(EditingState value, $Res Function(EditingState) _then) = _$EditingStateCopyWithImpl;
@useResult
$Res call({
 int currentStep, BsaInput bsaInput, PasiInput pasiInput, NapsiInput napsiInput, List<ComorbidityItem> comorbidities, List<ScoreImageItem> scoreImages, Patient? selectedPatient, String? patientName, String? patientMobile, String? patientGender, String patientCategory, String visitType, List<String> previousTreatments, double? weightKg, double? heightCm, int? sbp, int? dbp, bool saveToDb, bool generatePdf
});




}
/// @nodoc
class _$EditingStateCopyWithImpl<$Res>
    implements $EditingStateCopyWith<$Res> {
  _$EditingStateCopyWithImpl(this._self, this._then);

  final EditingState _self;
  final $Res Function(EditingState) _then;

/// Create a copy of CalculatorUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? currentStep = null,Object? bsaInput = null,Object? pasiInput = null,Object? napsiInput = null,Object? comorbidities = null,Object? scoreImages = null,Object? selectedPatient = freezed,Object? patientName = freezed,Object? patientMobile = freezed,Object? patientGender = freezed,Object? patientCategory = null,Object? visitType = null,Object? previousTreatments = null,Object? weightKg = freezed,Object? heightCm = freezed,Object? sbp = freezed,Object? dbp = freezed,Object? saveToDb = null,Object? generatePdf = null,}) {
  return _then(EditingState(
currentStep: null == currentStep ? _self.currentStep : currentStep // ignore: cast_nullable_to_non_nullable
as int,bsaInput: null == bsaInput ? _self.bsaInput : bsaInput // ignore: cast_nullable_to_non_nullable
as BsaInput,pasiInput: null == pasiInput ? _self.pasiInput : pasiInput // ignore: cast_nullable_to_non_nullable
as PasiInput,napsiInput: null == napsiInput ? _self.napsiInput : napsiInput // ignore: cast_nullable_to_non_nullable
as NapsiInput,comorbidities: null == comorbidities ? _self._comorbidities : comorbidities // ignore: cast_nullable_to_non_nullable
as List<ComorbidityItem>,scoreImages: null == scoreImages ? _self._scoreImages : scoreImages // ignore: cast_nullable_to_non_nullable
as List<ScoreImageItem>,selectedPatient: freezed == selectedPatient ? _self.selectedPatient : selectedPatient // ignore: cast_nullable_to_non_nullable
as Patient?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,patientMobile: freezed == patientMobile ? _self.patientMobile : patientMobile // ignore: cast_nullable_to_non_nullable
as String?,patientGender: freezed == patientGender ? _self.patientGender : patientGender // ignore: cast_nullable_to_non_nullable
as String?,patientCategory: null == patientCategory ? _self.patientCategory : patientCategory // ignore: cast_nullable_to_non_nullable
as String,visitType: null == visitType ? _self.visitType : visitType // ignore: cast_nullable_to_non_nullable
as String,previousTreatments: null == previousTreatments ? _self._previousTreatments : previousTreatments // ignore: cast_nullable_to_non_nullable
as List<String>,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,sbp: freezed == sbp ? _self.sbp : sbp // ignore: cast_nullable_to_non_nullable
as int?,dbp: freezed == dbp ? _self.dbp : dbp // ignore: cast_nullable_to_non_nullable
as int?,saveToDb: null == saveToDb ? _self.saveToDb : saveToDb // ignore: cast_nullable_to_non_nullable
as bool,generatePdf: null == generatePdf ? _self.generatePdf : generatePdf // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class CalculatingState implements CalculatorUiState {
  const CalculatingState();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalculatingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CalculatorUiState.calculating()';
}


}




/// @nodoc


class SuccessState implements CalculatorUiState {
  const SuccessState({required this.result});
  

 final  AssessmentCalculationResult result;

/// Create a copy of CalculatorUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuccessStateCopyWith<SuccessState> get copyWith => _$SuccessStateCopyWithImpl<SuccessState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuccessState&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode => Object.hash(runtimeType,result);

@override
String toString() {
  return 'CalculatorUiState.success(result: $result)';
}


}

/// @nodoc
abstract mixin class $SuccessStateCopyWith<$Res> implements $CalculatorUiStateCopyWith<$Res> {
  factory $SuccessStateCopyWith(SuccessState value, $Res Function(SuccessState) _then) = _$SuccessStateCopyWithImpl;
@useResult
$Res call({
 AssessmentCalculationResult result
});




}
/// @nodoc
class _$SuccessStateCopyWithImpl<$Res>
    implements $SuccessStateCopyWith<$Res> {
  _$SuccessStateCopyWithImpl(this._self, this._then);

  final SuccessState _self;
  final $Res Function(SuccessState) _then;

/// Create a copy of CalculatorUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? result = null,}) {
  return _then(SuccessState(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AssessmentCalculationResult,
  ));
}


}

/// @nodoc


class ErrorState implements CalculatorUiState {
  const ErrorState(this.message);
  

 final  String message;

/// Create a copy of CalculatorUiState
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
  return 'CalculatorUiState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ErrorStateCopyWith<$Res> implements $CalculatorUiStateCopyWith<$Res> {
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

/// Create a copy of CalculatorUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ErrorState(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
