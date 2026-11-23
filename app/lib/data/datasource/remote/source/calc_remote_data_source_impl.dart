import 'package:app/data/datasource/remote/api/calc_api.dart';
import 'package:app/data/datasource/remote/model/request/calc/calculate_request.dart';
import 'package:app/data/repository/source/remote/calc_remote_data_source.dart';
import 'package:app/domain/model/calc/assessment_result.dart';

class CalcRemoteDataSourceImpl extends CalcRemoteDataSource {
  final CalcApi _calcApi;

  CalcRemoteDataSourceImpl({required CalcApi calcApi})
      : _calcApi = calcApi;

  @override
  Future<AssessmentCalculationResult> calculate(CalculateRequest request) =>
      _calcApi.calculate(request);
}
