class PdfReportRecord {
  final String id;
  final String assessmentId;
  final String patientId;
  final String userId;
  final String? pdfUrl;
  final DateTime createdAt;

  const PdfReportRecord({
    required this.id,
    required this.assessmentId,
    required this.patientId,
    required this.userId,
    this.pdfUrl,
    required this.createdAt,
  });
}
