import 'package:app/domain/model/report/pdf_report_record.dart';
import 'package:app/domain/repository/report_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GenerateReportUseCase {
  final ReportRepository _reportRepository;

  GenerateReportUseCase({required ReportRepository reportRepository})
      : _reportRepository = reportRepository;

  Future<Result<PdfReportRecord>> call({required String assessmentId, required String patientId}) async {
    return await _reportRepository
        .generateReport(assessmentId: assessmentId, patientId: patientId)
        .then((record) => Result.success(record))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}
