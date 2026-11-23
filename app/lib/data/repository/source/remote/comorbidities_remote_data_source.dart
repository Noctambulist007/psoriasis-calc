import 'package:app/domain/model/calc/comorbidity_model.dart';

abstract class ComorbiditiesRemoteDataSource {
  Future<List<ComorbidityItem>> getComorbidities({String? category});
}
