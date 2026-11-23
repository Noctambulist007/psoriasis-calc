import 'package:app/data/datasource/remote/api/report_api.dart';
import 'package:app/data/repository/source/remote/report_remote_data_source.dart';
import 'package:app/domain/model/report/pdf_report_record.dart';

class ReportRemoteDataSourceImpl extends ReportRemoteDataSource {
  final ReportApi _reportApi;

  ReportRemoteDataSourceImpl({required ReportApi reportApi}) : _reportApi = reportApi;

  @override
  Future<List<PdfReportRecord>> getAllReports() => _reportApi.getAllReports();

  @override
  Future<PdfReportRecord> generateReport({required String assessmentId, required String patientId}) =>
      _reportApi.generateReport(assessmentId: assessmentId, patientId: patientId);

  @override
  Future<List<int>> downloadReportPdf({required String id}) =>
      _reportApi.downloadReportPdf(id: id);
}
