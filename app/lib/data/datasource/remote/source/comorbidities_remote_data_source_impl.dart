import 'package:app/data/datasource/remote/api/comorbidities_api.dart';
import 'package:app/data/repository/source/remote/comorbidities_remote_data_source.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';

class ComorbiditiesRemoteDataSourceImpl extends ComorbiditiesRemoteDataSource {
  final ComorbiditiesApi _comorbiditiesApi;

  ComorbiditiesRemoteDataSourceImpl({required ComorbiditiesApi comorbiditiesApi})
      : _comorbiditiesApi = comorbiditiesApi;

  @override
  Future<List<ComorbidityItem>> getComorbidities({String? category}) =>
      _comorbiditiesApi.getComorbidities(category: category);
}
