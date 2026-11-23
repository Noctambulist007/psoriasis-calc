import 'package:app/domain/model/assessment/assessment_record.dart';
import 'package:app/domain/repository/assessment_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetAssessmentsUseCase {
  final AssessmentRepository _assessmentRepository;

  GetAssessmentsUseCase({required AssessmentRepository assessmentRepository})
      : _assessmentRepository = assessmentRepository;

  Future<Result<List<AssessmentRecord>>> call({String? patientId}) async {
    return await _assessmentRepository
        .getAssessments(patientId: patientId)
        .then((items) => Result.success(items))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}
