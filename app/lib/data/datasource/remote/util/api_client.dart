import 'package:dio/dio.dart';
import 'package:app/domain/util/failure.dart';

typedef JSONObject = Map<String, dynamic>;
typedef Converter<T, R> = R Function(T response);
typedef HttpLibraryMethod<T> = Future<Response<T>> Function();

class ApiClient {
  final Dio _client;

  ApiClient({required Dio client}) : _client = client;

  Dio get dio => _client;

  Future<void> download({
    required String path,
    required String savePath,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _client.download(path, savePath, queryParameters: queryParameters);
    } on Exception catch (exception) {
      throw Failure.mapDioException(exception);
    }
  }

  Future<R> get<T, R>({
    required String path,
    Map<String, dynamic>? queryParameters,
    required Converter<T, R> converter,
  }) {
    return _mapException<T, R>(
      method: () => _client.get(path, queryParameters: queryParameters),
      converter: converter,
    );
  }

  Future<R> post<T, R>({
    required String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required Converter<T, R> converter,
  }) {
    return _mapException<T, R>(
      method: () => _client.post(path, data: data, queryParameters: queryParameters),
      converter: converter,
    );
  }

  Future<R> put<T, R>({
    required String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required Converter<T, R> converter,
  }) {
    return _mapException<T, R>(
      method: () => _client.put(path, data: data, queryParameters: queryParameters),
      converter: converter,
    );
  }

  Future<R> patch<T, R>({
    required String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required Converter<T, R> converter,
  }) {
    return _mapException<T, R>(
      method: () => _client.patch(path, data: data, queryParameters: queryParameters),
      converter: converter,
    );
  }

  Future<R> delete<T, R>({
    required String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required Converter<T, R> converter,
  }) {
    return _mapException<T, R>(
      method: () => _client.delete(path, data: data, queryParameters: queryParameters),
      converter: converter,
    );
  }

  Future<R> _mapException<T, R>({
    required HttpLibraryMethod<T> method,
    required Converter<T, R> converter,
  }) async {
    Response<T> response;
    try {
      response = await method();
    } on Exception catch (exception) {
      throw Failure.mapDioException(exception);
    }
    try {
      return converter(response.data as T);
    } on Exception catch (exception) {
      throw Failure.mapParsingException(exception);
    }
  }
}
