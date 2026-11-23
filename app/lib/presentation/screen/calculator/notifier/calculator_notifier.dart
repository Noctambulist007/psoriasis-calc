import 'package:app/domain/model/patient/patient.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/usecase/calc/calculate_assessment_use_case.dart';
import 'package:app/domain/usecase/comorbidities/get_comorbidities_use_case.dart';
import 'package:app/domain/usecase/score_images/get_score_images_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/calculator/state/calculator_ui_state.dart';

import 'package:app/domain/model/score_image/score_image_item.dart';

class CalculatorNotifier extends StateNotifier<CalculatorUiState> {
  static const List<ScoreImageItem> defaultScoreImages = [
    ScoreImageItem(id: 'ery-1', title: 'Erythema Grade 1 (Mild)', category: 'ERYTHEMA', grade: 1, imageUrl: '/res/assets/erythema/erythema1.jpg'),
    ScoreImageItem(id: 'ery-2', title: 'Erythema Grade 2 (Moderate)', category: 'ERYTHEMA', grade: 2, imageUrl: '/res/assets/erythema/erythema2.jpg'),
    ScoreImageItem(id: 'ery-3', title: 'Erythema Grade 3 (Severe)', category: 'ERYTHEMA', grade: 3, imageUrl: '/res/assets/erythema/erythema3.jpg'),
    ScoreImageItem(id: 'ery-4', title: 'Erythema Grade 4 (Very Severe)', category: 'ERYTHEMA', grade: 4, imageUrl: '/res/assets/erythema/erythema4.jpg'),

    ScoreImageItem(id: 'thk-1', title: 'Thickness Grade 1 (Mild)', category: 'THICKNESS', grade: 1, imageUrl: '/res/assets/thickness/thickness1.jpg'),
    ScoreImageItem(id: 'thk-2', title: 'Thickness Grade 2 (Moderate)', category: 'THICKNESS', grade: 2, imageUrl: '/res/assets/thickness/thickness2.jpg'),
    ScoreImageItem(id: 'thk-3', title: 'Thickness Grade 3 (Severe)', category: 'THICKNESS', grade: 3, imageUrl: '/res/assets/thickness/thickness3.jpg'),
    ScoreImageItem(id: 'thk-4', title: 'Thickness Grade 4 (Very Severe)', category: 'THICKNESS', grade: 4, imageUrl: '/res/assets/thickness/thickness4.jpg'),

    ScoreImageItem(id: 'scl-1', title: 'Scaling Grade 1 (Mild)', category: 'SCALING', grade: 1, imageUrl: '/res/assets/scaling/scaling1.jpg'),
    ScoreImageItem(id: 'scl-2', title: 'Scaling Grade 2 (Moderate)', category: 'SCALING', grade: 2, imageUrl: '/res/assets/scaling/scaling2.jpg'),
    ScoreImageItem(id: 'scl-3', title: 'Scaling Grade 3 (Severe)', category: 'SCALING', grade: 3, imageUrl: '/res/assets/scaling/scaling3.jpg'),
    ScoreImageItem(id: 'scl-4', title: 'Scaling Grade 4 (Very Severe)', category: 'SCALING', grade: 4, imageUrl: '/res/assets/scaling/scaling4.jpg'),

    ScoreImageItem(id: 'nail-1', title: 'Nail Reference Grade 1', category: 'NAIL', grade: 1, imageUrl: '/res/assets/nail/nail1.png'),
    ScoreImageItem(id: 'nail-2', title: 'Nail Reference Grade 2', category: 'NAIL', grade: 2, imageUrl: '/res/assets/nail/nail2.png'),
    ScoreImageItem(id: 'nail-3', title: 'Nail Reference Grade 3', category: 'NAIL', grade: 3, imageUrl: '/res/assets/nail/nail3.png'),
    ScoreImageItem(id: 'nail-4', title: 'Nail Reference Grade 4', category: 'NAIL', grade: 4, imageUrl: '/res/assets/nail/nail4.png'),

    ScoreImageItem(id: 'fng-1', title: 'Thumb Finger Diagram', category: 'FINGER', grade: 1, imageUrl: '/res/assets/finger/finger-1-thumb.jpeg'),
    ScoreImageItem(id: 'fng-2', title: 'Index Finger Diagram', category: 'FINGER', grade: 2, imageUrl: '/res/assets/finger/finger-2-index.jpeg'),
    ScoreImageItem(id: 'fng-3', title: 'Middle Finger Diagram', category: 'FINGER', grade: 3, imageUrl: '/res/assets/finger/finger-3-middle.jpeg'),
    ScoreImageItem(id: 'fng-4', title: 'Ring Finger Diagram', category: 'FINGER', grade: 4, imageUrl: '/res/assets/finger/finger-4-ring.jpeg'),
    ScoreImageItem(id: 'fng-5', title: 'Pinky Finger Diagram', category: 'FINGER', grade: 5, imageUrl: '/res/assets/finger/finger-5-pinky.jpeg'),
  ];

  CalculatorNotifier()
      : super(CalculatorUiState.editing(
          napsiInput: NapsiInput.defaultTenFingers(),
          scoreImages: defaultScoreImages,
        )) {
    initComorbidities();
    loadScoreImages();
  }

  Future<void> loadScoreImages() async {
    try {
      final useCase = getIt<GetScoreImagesUseCase>();
      final result = await useCase();
      result.whenOrNull(
        success: (images) {
          if (images.isNotEmpty && state is EditingState) {
            state = (state as EditingState).copyWith(scoreImages: images);
          }
        },
      );
    } catch (_) {}
  }


  Future<void> initComorbidities() async {
    final useCase = getIt<GetComorbiditiesUseCase>();
    final result = await useCase();

    result.when(
      success: (items) {
        if (state is EditingState) {
          final curr = state as EditingState;
          state = curr.copyWith(comorbidities: items);
        }
      },
      failure: (failure) {
        state = CalculatorUiState.error(failure.message);
      },
    );
  }

  void setStep(int step) {
    if (state is EditingState) {
      state = (state as EditingState).copyWith(currentStep: step);
    }
  }

  void selectPatient(Patient? patient) {
    if (state is EditingState) {
      final curr = state as EditingState;
      if (patient == null) {
        state = curr.copyWith(
          selectedPatient: null,
          visitType: 'BASELINE',
        );
        return;
      }

      final pastCount = patient.assessments?.length ?? 0;
      final String autoVisitType;
      if (pastCount == 0) {
        autoVisitType = 'BASELINE';
      } else if (pastCount == 1) {
        autoVisitType = 'WEEK_4';
      } else if (pastCount == 2) {
        autoVisitType = 'WEEK_8';
      } else if (pastCount == 3) {
        autoVisitType = 'WEEK_12';
      } else {
        autoVisitType = 'WEEK_16';
      }

      state = curr.copyWith(
        selectedPatient: patient,
        patientName: patient.name,
        patientMobile: patient.mobileNumber ?? curr.patientMobile,
        patientGender: patient.gender ?? curr.patientGender,
        patientCategory: patient.category ?? curr.patientCategory,
        previousTreatments: patient.previousTreatments ?? curr.previousTreatments,
        visitType: autoVisitType,
      );
    }
  }

  void clearSelectedPatient() {
    if (state is EditingState) {
      final curr = state as EditingState;
      state = curr.copyWith(
        selectedPatient: null,
        visitType: 'BASELINE',
      );
    }
  }

  void setVisitType(String visitType) {
    if (state is EditingState) {
      state = (state as EditingState).copyWith(visitType: visitType);
    }
  }

  void setPatientCategory(String category) {
    if (state is EditingState) {
      state = (state as EditingState).copyWith(patientCategory: category);
    }
  }

  void updatePatientInfo({
    String? name,
    String? mobile,
    String? gender,
    String? category,
    String? visitType,
    List<String>? previousTreatments,
    double? weightKg,
    double? heightCm,
    int? sbp,
    int? dbp,
    bool? saveToDb,
    bool? generatePdf,
  }) {
    if (state is EditingState) {
      final curr = state as EditingState;
      state = curr.copyWith(
        patientName: name ?? curr.patientName,
        patientMobile: mobile ?? curr.patientMobile,
        patientGender: gender ?? curr.patientGender,
        patientCategory: category ?? curr.patientCategory,
        visitType: visitType ?? curr.visitType,
        previousTreatments: previousTreatments ?? curr.previousTreatments,
        weightKg: weightKg ?? curr.weightKg,
        heightCm: heightCm ?? curr.heightCm,
        sbp: sbp ?? curr.sbp,
        dbp: dbp ?? curr.dbp,
        saveToDb: saveToDb ?? curr.saveToDb,
        generatePdf: generatePdf ?? curr.generatePdf,
      );
    }
  }


  void updateBsa(BsaInput bsaInput) {
    if (state is EditingState) {
      state = (state as EditingState).copyWith(bsaInput: bsaInput);
    }
  }

  void updatePasi(PasiInput pasiInput) {
    if (state is EditingState) {
      state = (state as EditingState).copyWith(pasiInput: pasiInput);
    }
  }

  void updateNapsi(NapsiInput napsiInput) {
    if (state is EditingState) {
      state = (state as EditingState).copyWith(napsiInput: napsiInput);
    }
  }

  void toggleComorbidity(String key) {
    if (state is EditingState) {
      final curr = state as EditingState;
      final updatedList = curr.comorbidities.map((item) {
        if (item.key == key) {
          return item.copyWith(isSelected: !item.isSelected);
        }
        return item;
      }).toList();
      state = curr.copyWith(comorbidities: updatedList);
    }
  }

  Future<void> submitCalculation() async {
    if (state is! EditingState) return;
    final curr = state as EditingState;

    state = const CalculatorUiState.calculating();

    final useCase = getIt<CalculateAssessmentUseCase>();

    String? subcategory;
    String category = curr.patientCategory;
    if (category.contains(' • ')) {
      final parts = category.split(' • ');
      category = parts[0];
      subcategory = parts.sublist(1).join(' • ');
    } else if (curr.selectedPatient?.subcategory != null) {
      subcategory = curr.selectedPatient!.subcategory;
    }

    String? firstTx = curr.selectedPatient?.firstTreatment;
    String? secondTx = curr.selectedPatient?.secondTreatment;
    for (final t in curr.previousTreatments) {
      if (firstTx == null && t.startsWith('1st: ')) {
        firstTx = t.replaceFirst('1st: ', '').trim();
      } else if (secondTx == null && t.startsWith('2nd: ')) {
        secondTx = t.replaceFirst('2nd: ', '').trim();
      }
    }

    final result = await useCase(
      patientId: curr.selectedPatient?.id,
      patientName: curr.patientName,
      patientMobile: curr.patientMobile,
      patientGender: curr.patientGender,
      patientCategory: category,
      patientSubcategory: subcategory,
      firstTreatment: firstTx,
      secondTreatment: secondTx,
      visitType: curr.visitType,
      previousTreatments: curr.previousTreatments,
      bsaInput: curr.bsaInput,
      pasiInput: curr.pasiInput,
      napsiInput: curr.napsiInput,
      comorbiditiesInput: curr.comorbidities,
      saveToDb: curr.saveToDb,
    );

    state = result.when(
      success: (res) => CalculatorUiState.success(result: res),
      failure: (failure) => CalculatorUiState.error(failure.message),
    );
  }

  void reset() {
    state = CalculatorUiState.editing(napsiInput: NapsiInput.defaultTenFingers());
    initComorbidities();
  }
}
