import 'package:app/domain/model/calc/comorbidity_model.dart';

abstract class ComorbiditiesApi {
  Future<List<ComorbidityItem>> getComorbidities({String? category});
}
