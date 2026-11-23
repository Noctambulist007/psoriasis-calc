import 'package:app/data/repository/source/remote/comorbidities_remote_data_source.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/repository/comorbidities_repository.dart';

class ComorbiditiesRepositoryImpl implements ComorbiditiesRepository {
  final ComorbiditiesRemoteDataSource comorbiditiesRemoteDataSource;

  ComorbiditiesRepositoryImpl({required this.comorbiditiesRemoteDataSource});

  @override
  Future<List<ComorbidityItem>> getComorbidities({String? category}) =>
      comorbiditiesRemoteDataSource.getComorbidities(category: category);
}
