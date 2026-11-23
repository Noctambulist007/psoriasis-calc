import 'package:app/domain/model/calc/comorbidity_model.dart';

abstract class ComorbiditiesRepository {
  Future<List<ComorbidityItem>> getComorbidities({String? category});
}
