import 'package:app/data/repository/source/remote/report_remote_data_source.dart';
import 'package:app/domain/model/report/pdf_report_record.dart';
import 'package:app/domain/repository/report_repository.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource reportRemoteDataSource;

  ReportRepositoryImpl({required this.reportRemoteDataSource});

  @override
  Future<List<PdfReportRecord>> getAllReports() => reportRemoteDataSource.getAllReports();

  @override
  Future<PdfReportRecord> generateReport({required String assessmentId, required String patientId}) =>
      reportRemoteDataSource.generateReport(assessmentId: assessmentId, patientId: patientId);

  @override
  Future<List<int>> downloadReportPdf({required String id}) =>
      reportRemoteDataSource.downloadReportPdf(id: id);
}
