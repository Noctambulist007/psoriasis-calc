import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/repository/comorbidities_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetComorbiditiesUseCase {
  final ComorbiditiesRepository _comorbiditiesRepository;

  GetComorbiditiesUseCase({required ComorbiditiesRepository comorbiditiesRepository})
      : _comorbiditiesRepository = comorbiditiesRepository;

  Future<Result<List<ComorbidityItem>>> call({String? category}) async {
    return await _comorbiditiesRepository
        .getComorbidities(category: category)
        .then((items) => Result.success(items))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}
