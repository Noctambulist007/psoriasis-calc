import 'dart:io';
import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/usecase/auth/get_current_user_use_case.dart';
import 'package:app/domain/usecase/auth/get_doctor_profile_use_case.dart';
import 'package:app/domain/usecase/auth/login_use_case.dart';
import 'package:app/domain/usecase/auth/logout_use_case.dart';
import 'package:app/domain/usecase/auth/register_doctor_use_case.dart';
import 'package:app/domain/usecase/auth/update_doctor_profile_use_case.dart';
import 'package:app/domain/usecase/auth/upload_doctor_avatar_use_case.dart';
import 'package:app/domain/usecase/patient/get_patients_use_case.dart';
import 'package:app/domain/usecase/patient/update_patient_use_case.dart';
import 'package:app/domain/usecase/patient/delete_patient_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/doctor/state/doctor_ui_state.dart';

class DoctorNotifier extends StateNotifier<DoctorUiState> {
  DoctorNotifier() : super(const DoctorUiState.unauthenticated()) {
    checkCurrentSession();
  }

  void checkCurrentSession() {
    final currentSession = getIt<GetCurrentUserUseCase>()();
    if (currentSession != null) {
      loadDoctorPortal(currentSession);
    } else {
      state = const DoctorUiState.unauthenticated();
    }
  }

  Future<void> login(String identifier, String password) async {
    state = const DoctorUiState.loading();

    final loginUseCase = getIt<LoginUseCase>();
    final result = await loginUseCase(identifier: identifier, password: password);

    result.when(
      success: (session) => loadDoctorPortal(session),
      failure: (failure) => state = DoctorUiState.error(failure.message),
    );
  }

  Future<void> signup({
    required String code,
    required String phone,
    required String name,
    required String password,
    String? email,
    String? specialization,
    String? hospital,
    String? degrees,
    String? regNumber,
  }) async {
    state = const DoctorUiState.loading();

    final registerUseCase = getIt<RegisterDoctorUseCase>();
    final result = await registerUseCase(
      code: code,
      phone: phone,
      name: name,
      password: password,
      email: email,
      specialization: specialization,
      hospital: hospital,
      degrees: degrees,
      regNumber: regNumber,
    );

    result.when(
      success: (session) => loadDoctorPortal(session),
      failure: (failure) => state = DoctorUiState.error(failure.message),
    );
  }

  Future<void> loadDoctorPortal(UserSession session, {String? search}) async {
    state = const DoctorUiState.loading();

    // Fetch fresh profile & patients
    final profileUseCase = getIt<GetDoctorProfileUseCase>();
    final patientsUseCase = getIt<GetPatientsUseCase>();

    final profileRes = await profileUseCase();
    final patientsRes = await patientsUseCase(search: search);

    final doctor = profileRes.when(
      success: (doc) => doc,
      failure: (_) => session,
    );

    final patients = patientsRes.when(
      success: (list) => list,
      failure: (_) => <Patient>[],
    );

    state = DoctorUiState.authenticated(
      doctor: doctor,
      patients: patients,
      searchQuery: search,
    );
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? specialization,
    String? hospital,
    String? degrees,
    String? regNumber,
    String? bio,
    String? consultationHours,
  }) async {
    final updateUseCase = getIt<UpdateDoctorProfileUseCase>();
    final result = await updateUseCase(
      name: name,
      phone: phone,
      email: email,
      specialization: specialization,
      hospital: hospital,
      degrees: degrees,
      regNumber: regNumber,
      bio: bio,
      consultationHours: consultationHours,
    );

    return result.when(
      success: (updatedDoctor) {
        state.whenOrNull(
          authenticated: (doctor, patients, searchQuery) {
            state = DoctorUiState.authenticated(
              doctor: updatedDoctor,
              patients: patients,
              searchQuery: searchQuery,
            );
          },
        );
        return true;
      },
      failure: (f) => false,
    );
  }

  Future<String?> uploadAvatar(File file) async {
    // Client-side 5 MB max file size limit check (5 * 1024 * 1024 bytes)
    final fileSize = await file.length();
    if (fileSize > 5 * 1024 * 1024) {
      return 'Image exceeds 5MB size limit. Please choose a smaller image.';
    }

    final uploadUseCase = getIt<UploadDoctorAvatarUseCase>();
    final result = await uploadUseCase(file);

    return result.when(
      success: (updatedDoctor) {
        state.whenOrNull(
          authenticated: (doctor, patients, searchQuery) {
            state = DoctorUiState.authenticated(
              doctor: updatedDoctor,
              patients: patients,
              searchQuery: searchQuery,
            );
          },
        );
        return null;
      },
      failure: (f) => f.message,
    );
  }

  Future<void> refreshPatients({String? search}) async {
    state.whenOrNull(
      authenticated: (doctor, patients, _) async {
        final patientsUseCase = getIt<GetPatientsUseCase>();
        final res = await patientsUseCase(search: search);
        res.when(
          success: (list) {
            state = DoctorUiState.authenticated(
              doctor: doctor,
              patients: list,
              searchQuery: search,
            );
          },
          failure: (_) {},
        );
      },
    );
  }

  Future<bool> deletePatient(String patientId) async {
    final deleteUseCase = getIt<DeletePatientUseCase>();
    final result = await deleteUseCase(patientId);

    return result.when(
      success: (_) {
        state.whenOrNull(
          authenticated: (doctor, patients, searchQuery) {
            final updatedList = patients.where((p) => p.id != patientId).toList();
            state = DoctorUiState.authenticated(
              doctor: doctor,
              patients: updatedList,
              searchQuery: searchQuery,
            );
          },
        );
        return true;
      },
      failure: (_) => false,
    );
  }

  Future<bool> updatePatient({
    required String id,
    String? name,
    String? mobileNumber,
    String? gender,
    DateTime? dateOfBirth,
    String? category,
    String? subcategory,
    String? firstTreatment,
    String? secondTreatment,
    dynamic additionalTreatments,
    String? notes,
    List<String>? previousTreatments,
  }) async {
    final updateUseCase = getIt<UpdatePatientUseCase>();
    final result = await updateUseCase(
      id: id,
      name: name,
      mobileNumber: mobileNumber,
      gender: gender,
      dateOfBirth: dateOfBirth,
      category: category,
      subcategory: subcategory,
      firstTreatment: firstTreatment,
      secondTreatment: secondTreatment,
      additionalTreatments: additionalTreatments,
      notes: notes,
      previousTreatments: previousTreatments,
    );

    return result.when(
      success: (updatedPatient) {
        state.whenOrNull(
          authenticated: (doctor, patients, searchQuery) {
            final updatedList = patients.map((p) => p.id == id ? updatedPatient : p).toList();
            state = DoctorUiState.authenticated(
              doctor: doctor,
              patients: updatedList,
              searchQuery: searchQuery,
            );
          },
        );
        return true;
      },
      failure: (_) => false,
    );
  }

  Future<void> logout() async {
    final logoutUseCase = getIt<LogoutUseCase>();
    await logoutUseCase();
    state = const DoctorUiState.unauthenticated();
  }
}
