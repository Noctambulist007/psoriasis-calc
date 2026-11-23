import 'package:get_it/get_it.dart';
import 'package:app/data/datasource/local/source/auth_local_data_source_impl.dart';
import 'package:app/data/datasource/local/source/settings_local_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/admin_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/assessment_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/auth_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/calc_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/comorbidities_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/content_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/patient_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/promo_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/report_remote_data_source_impl.dart';
import 'package:app/data/datasource/remote/source/score_images_remote_data_source_impl.dart';
import 'package:app/data/repository/source/local/auth_local_data_source.dart';
import 'package:app/data/repository/source/local/settings_local_data_source.dart';
import 'package:app/data/repository/source/remote/admin_remote_data_source.dart';
import 'package:app/data/repository/source/remote/assessment_remote_data_source.dart';
import 'package:app/data/repository/source/remote/auth_remote_data_source.dart';
import 'package:app/data/repository/source/remote/calc_remote_data_source.dart';
import 'package:app/data/repository/source/remote/comorbidities_remote_data_source.dart';
import 'package:app/data/repository/source/remote/content_remote_data_source.dart';
import 'package:app/data/repository/source/remote/patient_remote_data_source.dart';
import 'package:app/data/repository/source/remote/promo_remote_data_source.dart';
import 'package:app/data/repository/source/remote/report_remote_data_source.dart';
import 'package:app/data/repository/source/remote/score_images_remote_data_source.dart';

import 'package:app/data/datasource/remote/source/news_remote_data_source.dart';
import 'package:app/data/datasource/remote/source/news_remote_data_source_impl.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpDataSourceModule() async {
  // Local DataSources
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sharedPref: getIt()),
  );
  getIt.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sharedPref: getIt()),
  );

  // Remote DataSources
  getIt.registerLazySingleton<PromoRemoteDataSource>(
    () => PromoRemoteDataSourceImpl(promoApi: getIt()),
  );
  getIt.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSourceImpl(newsApi: getIt()),
  );
  getIt.registerLazySingleton<ContentRemoteDataSource>(
    () => ContentRemoteDataSourceImpl(contentApi: getIt()),
  );
  getIt.registerLazySingleton<ScoreImagesRemoteDataSource>(
    () => ScoreImagesRemoteDataSourceImpl(scoreImagesApi: getIt()),
  );
  getIt.registerLazySingleton<ComorbiditiesRemoteDataSource>(
    () => ComorbiditiesRemoteDataSourceImpl(comorbiditiesApi: getIt()),
  );
  getIt.registerLazySingleton<CalcRemoteDataSource>(
    () => CalcRemoteDataSourceImpl(calcApi: getIt()),
  );
  getIt.registerLazySingleton<PatientRemoteDataSource>(
    () => PatientRemoteDataSourceImpl(patientApi: getIt()),
  );
  getIt.registerLazySingleton<AssessmentRemoteDataSource>(
    () => AssessmentRemoteDataSourceImpl(assessmentApi: getIt()),
  );
  getIt.registerLazySingleton<ReportRemoteDataSource>(
    () => ReportRemoteDataSourceImpl(reportApi: getIt()),
  );
  getIt.registerLazySingleton<AdminRemoteDataSource>(
    () => AdminRemoteDataSourceImpl(adminApi: getIt()),
  );
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(authApi: getIt()),
  );
}
