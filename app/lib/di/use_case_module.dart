import 'package:get_it/get_it.dart';
import 'package:app/domain/usecase/admin/get_admin_dashboard_use_case.dart';
import 'package:app/domain/usecase/assessment/get_assessments_use_case.dart';
import 'package:app/domain/usecase/auth/get_current_user_use_case.dart';
import 'package:app/domain/usecase/auth/login_use_case.dart';
import 'package:app/domain/usecase/auth/logout_use_case.dart';
import 'package:app/domain/usecase/calc/calculate_assessment_use_case.dart';
import 'package:app/domain/usecase/comorbidities/get_comorbidities_use_case.dart';
import 'package:app/domain/usecase/content/get_guide_by_slug_use_case.dart';
import 'package:app/domain/usecase/content/get_medical_guides_use_case.dart';
import 'package:app/domain/usecase/patient/create_patient_use_case.dart';
import 'package:app/domain/usecase/patient/update_patient_use_case.dart';
import 'package:app/domain/usecase/patient/delete_patient_use_case.dart';
import 'package:app/domain/usecase/patient/get_patient_detail_use_case.dart';
import 'package:app/domain/usecase/patient/get_patients_use_case.dart';
import 'package:app/domain/usecase/promo/get_promo_banners_use_case.dart';
import 'package:app/domain/usecase/report/generate_report_use_case.dart';
import 'package:app/domain/usecase/score_images/get_score_images_use_case.dart';

import 'package:app/domain/usecase/news/get_breaking_news_use_case.dart';

import 'package:app/domain/usecase/auth/register_doctor_use_case.dart';
import 'package:app/domain/usecase/auth/get_doctor_profile_use_case.dart';
import 'package:app/domain/usecase/auth/update_doctor_profile_use_case.dart';
import 'package:app/domain/usecase/auth/upload_doctor_avatar_use_case.dart';
import 'package:app/domain/usecase/assessment/record_visit_entry_use_case.dart';
import 'package:app/domain/usecase/app_config/check_app_update_use_case.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpUseCaseModule() async {
  getIt.registerLazySingleton(() => CalculateAssessmentUseCase(calcRepository: getIt()));
  getIt.registerLazySingleton(() => GetMedicalGuidesUseCase(contentRepository: getIt()));
  getIt.registerLazySingleton(() => GetGuideBySlugUseCase(contentRepository: getIt()));
  getIt.registerLazySingleton(() => GetScoreImagesUseCase(scoreImagesRepository: getIt()));
  getIt.registerLazySingleton(() => GetPromoBannersUseCase(promoRepository: getIt()));
  getIt.registerLazySingleton(() => GetBreakingNewsUseCase(newsRepository: getIt()));
  getIt.registerLazySingleton(() => GetComorbiditiesUseCase(comorbiditiesRepository: getIt()));
  getIt.registerLazySingleton(() => LoginUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => LogoutUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => GetCurrentUserUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => RegisterDoctorUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => GetDoctorProfileUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => UpdateDoctorProfileUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => UploadDoctorAvatarUseCase(authRepository: getIt()));
  getIt.registerLazySingleton(() => GetPatientsUseCase(patientRepository: getIt()));
  getIt.registerLazySingleton(() => GetPatientDetailUseCase(patientRepository: getIt()));
  getIt.registerLazySingleton(() => CreatePatientUseCase(patientRepository: getIt()));
  getIt.registerLazySingleton(() => UpdatePatientUseCase(patientRepository: getIt()));
  getIt.registerLazySingleton(() => DeletePatientUseCase(patientRepository: getIt()));
  getIt.registerLazySingleton(() => GetAssessmentsUseCase(assessmentRepository: getIt()));
  getIt.registerLazySingleton(() => RecordVisitEntryUseCase(assessmentRepository: getIt()));
  getIt.registerLazySingleton(() => GenerateReportUseCase(reportRepository: getIt()));
  getIt.registerLazySingleton(() => GetAdminDashboardUseCase(adminRepository: getIt()));
  getIt.registerLazySingleton(() => CheckAppUpdateUseCase(repository: getIt()));
}
