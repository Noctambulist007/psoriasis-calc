import 'package:app/data/datasource/remote/model/request/calc/calculate_request.dart';
import 'package:app/domain/model/calc/assessment_result.dart';

abstract class CalcRemoteDataSource {
  Future<AssessmentCalculationResult> calculate(CalculateRequest request);
}
