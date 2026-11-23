import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:app/data/datasource/remote/api/admin_api.dart';
import 'package:app/data/datasource/remote/api/admin_api_impl.dart';
import 'package:app/data/datasource/remote/api/assessment_api.dart';
import 'package:app/data/datasource/remote/api/assessment_api_impl.dart';
import 'package:app/data/datasource/remote/api/auth_api.dart';
import 'package:app/data/datasource/remote/api/auth_api_impl.dart';
import 'package:app/data/datasource/remote/api/comorbidities_api.dart';
import 'package:app/data/datasource/remote/api/comorbidities_api_impl.dart';
import 'package:app/data/datasource/remote/api/content_api.dart';
import 'package:app/data/datasource/remote/api/content_api_impl.dart';
import 'package:app/data/datasource/remote/api/calc_api.dart';
import 'package:app/data/datasource/remote/api/calc_api_impl.dart';
import 'package:app/data/datasource/remote/api/patient_api.dart';
import 'package:app/data/datasource/remote/api/patient_api_impl.dart';
import 'package:app/data/datasource/remote/api/promo_api.dart';
import 'package:app/data/datasource/remote/api/promo_api_impl.dart';
import 'package:app/data/datasource/remote/api/report_api.dart';
import 'package:app/data/datasource/remote/api/report_api_impl.dart';
import 'package:app/data/datasource/remote/api/score_images_api.dart';
import 'package:app/data/datasource/remote/api/score_images_api_impl.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/repository/source/local/auth_local_data_source.dart';
import 'package:app/data/datasource/remote/api/news_api.dart';
import 'package:app/data/datasource/remote/api/news_api_impl.dart';
import 'package:app/presentation/util/app_constants.dart';
import 'package:app/data/datasource/remote/api/app_config_api.dart';
import 'package:app/data/datasource/remote/api/app_config_api_impl.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpNetworkModule() async {
  final options = BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(options);

  if (dio.httpClientAdapter is IOHttpClientAdapter) {
    (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      return client;
    };
  }

  // Add auth token interceptor
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (getIt.isRegistered<AuthLocalDataSource>()) {
          final session = getIt<AuthLocalDataSource>().getSession();
          if (session != null && session.accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer ${session.accessToken}';
          }
        }
        return handler.next(options);
      },
    ),
  );

  // Add pretty dio logger for debugging only in debug builds to prevent release lag
  if (kDebugMode) {
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: false,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    );
  }

  getIt.registerLazySingleton<Dio>(() => dio);
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(client: getIt()));

  // APIs
  getIt.registerLazySingleton<PromoApi>(() => PromoApiImpl(client: getIt()));
  getIt.registerLazySingleton<NewsApi>(() => NewsApiImpl(client: getIt()));
  getIt.registerLazySingleton<ContentApi>(() => ContentApiImpl(client: getIt()));
  getIt.registerLazySingleton<ScoreImagesApi>(() => ScoreImagesApiImpl(client: getIt()));
  getIt.registerLazySingleton<ComorbiditiesApi>(() => ComorbiditiesApiImpl(client: getIt()));
  getIt.registerLazySingleton<CalcApi>(() => CalcApiImpl(client: getIt()));
  getIt.registerLazySingleton<PatientApi>(() => PatientApiImpl(client: getIt()));
  getIt.registerLazySingleton<AssessmentApi>(() => AssessmentApiImpl(client: getIt()));
  getIt.registerLazySingleton<ReportApi>(() => ReportApiImpl(client: getIt()));
  getIt.registerLazySingleton<AdminApi>(() => AdminApiImpl(client: getIt()));
  getIt.registerLazySingleton<AuthApi>(() => AuthApiImpl(client: getIt()));
  getIt.registerLazySingleton<AppConfigApi>(() => AppConfigApiImpl(client: getIt()));
}
