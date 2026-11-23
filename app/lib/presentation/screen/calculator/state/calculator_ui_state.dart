import 'package:app/domain/model/patient/patient.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/domain/model/calc/assessment_result.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';

part 'calculator_ui_state.freezed.dart';

@freezed
class CalculatorUiState with _$CalculatorUiState {
  const factory CalculatorUiState.initial() = InitialState;
  const factory CalculatorUiState.editing({
    @Default(0) int currentStep, // 0: Patient, 1: BSA, 2: PASI, 3: NAPSI, 4: Comorbidities
    @Default(BsaInput()) BsaInput bsaInput,
    @Default(PasiInput()) PasiInput pasiInput,
    required NapsiInput napsiInput,
    @Default([]) List<ComorbidityItem> comorbidities,
    @Default([]) List<ScoreImageItem> scoreImages,
    Patient? selectedPatient,
    String? patientName,
    String? patientMobile,
    String? patientGender,
    @Default('Plaque Psoriasis') String patientCategory,
    @Default('BASELINE') String visitType,
    @Default([]) List<String> previousTreatments,
    double? weightKg,
    double? heightCm,
    int? sbp,
    int? dbp,
    @Default(true) bool saveToDb,
    @Default(true) bool generatePdf,
  }) = EditingState;



  const factory CalculatorUiState.calculating() = CalculatingState;
  const factory CalculatorUiState.success({
    required AssessmentCalculationResult result,
  }) = SuccessState;
  const factory CalculatorUiState.error(String message) = ErrorState;
}
