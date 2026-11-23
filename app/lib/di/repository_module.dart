import 'package:get_it/get_it.dart';
import 'package:app/data/repository/admin_repository_impl.dart';
import 'package:app/data/repository/assessment_repository_impl.dart';
import 'package:app/data/repository/auth_repository_impl.dart';
import 'package:app/data/repository/calc_repository_impl.dart';
import 'package:app/data/repository/comorbidities_repository_impl.dart';
import 'package:app/data/repository/content_repository_impl.dart';
import 'package:app/data/repository/patient_repository_impl.dart';
import 'package:app/data/repository/promo_repository_impl.dart';
import 'package:app/data/repository/report_repository_impl.dart';
import 'package:app/data/repository/score_images_repository_impl.dart';
import 'package:app/domain/repository/admin_repository.dart';
import 'package:app/domain/repository/assessment_repository.dart';
import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/repository/calc_repository.dart';
import 'package:app/domain/repository/comorbidities_repository.dart';
import 'package:app/domain/repository/content_repository.dart';
import 'package:app/domain/repository/patient_repository.dart';
import 'package:app/domain/repository/promo_repository.dart';
import 'package:app/domain/repository/report_repository.dart';
import 'package:app/domain/repository/score_images_repository.dart';

import 'package:app/data/repository/news_repository_impl.dart';
import 'package:app/domain/repository/news_repository.dart';
import 'package:app/data/repository/app_config_repository_impl.dart';
import 'package:app/domain/repository/app_config_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpRepositoryModule() async {
  getIt.registerLazySingleton<PromoRepository>(
    () => PromoRepositoryImpl(promoRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<ContentRepository>(
    () => ContentRepositoryImpl(contentRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<ScoreImagesRepository>(
    () => ScoreImagesRepositoryImpl(scoreImagesRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<ComorbiditiesRepository>(
    () => ComorbiditiesRepositoryImpl(comorbiditiesRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<CalcRepository>(
    () => CalcRepositoryImpl(calcRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<PatientRepository>(
    () => PatientRepositoryImpl(patientRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<AssessmentRepository>(
    () => AssessmentRepositoryImpl(assessmentRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<ReportRepository>(
    () => ReportRepositoryImpl(reportRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(adminRemoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authRemoteDataSource: getIt(),
      authLocalDataSource: getIt(),
    ),
  );
  getIt.registerLazySingleton<AppConfigRepository>(
    () => AppConfigRepositoryImpl(api: getIt()),
  );
}
