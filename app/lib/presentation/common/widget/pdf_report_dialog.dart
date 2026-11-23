import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:app/domain/model/calc/assessment_result.dart';
import 'package:app/presentation/theme/color.dart';

class PdfReportDialog extends StatelessWidget {
  final AssessmentCalculationResult result;

  const PdfReportDialog({super.key, required this.result});

  static void show(BuildContext context, AssessmentCalculationResult result) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PdfReportDialog(result: result),
    );
  }

  static Future<void> downloadPdf(BuildContext context, AssessmentCalculationResult result) async {
    if (result.pdfBase64 == null || result.pdfBase64!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF report payload is not available.')),
      );
      return;
    }
    try {
      final bytes = base64Decode(result.pdfBase64!);
      final dir = await getTemporaryDirectory();
      final filename = 'Psoriasis_Assessment_Report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes, flush: true);

      // ignore: deprecated_member_use
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf', name: 'Psoriasis_Assessment_Report.pdf')],
        text: 'Official Psoriasis Evaluation Medical Report (AEDV Protocol 2026)',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save/download PDF file: ${e.toString()}')),
        );
      }
    }
  }

  Future<File?> _savePdfToTempFile() async {
    if (result.pdfBase64 == null || result.pdfBase64!.isEmpty) return null;
    try {
      final bytes = base64Decode(result.pdfBase64!);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/Psoriasis_Assessment_Report_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      return file;
    } catch (e) {
      return null;
    }
  }

  Future<void> _shareOrOpenPdf(BuildContext context) async {
    try {
      final file = await _savePdfToTempFile();
      if (file != null) {
        // ignore: deprecated_member_use
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'application/pdf', name: 'Psoriasis_Assessment_Report.pdf')],
          text: 'Official Psoriasis Evaluation Medical Report (AEDV Protocol 2026)',
        );
      } else {
        final text = 'Psoriasis Evaluation:\n'
            'BSA: ${result.bsa.bsaTotal.toStringAsFixed(1)}%\n'
            'PASI: ${result.pasi.score.toStringAsFixed(1)}\n'
            'NAPSI: ${result.napsi.totalScore}/80\n'
            'Comorbidities: ${result.comorbidity.totalCount} Risk(s)\n'
            'Generated via PAC Easy';
        // ignore: deprecated_member_use
        await Share.share(text);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open PDF file: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header drag handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(CupertinoIcons.doc_text_fill, color: AppColors.error, size: 28),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Official Medical PDF Report',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.xmark),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),

          // Content Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient Banner
                  if (result.patientName != null && result.patientName!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryBlueBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(CupertinoIcons.person_solid, color: AppColors.primaryBlue),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${result.patientName!}${result.patientMobile != null && result.patientMobile!.isNotEmpty ? " • Mobile/ID: ${result.patientMobile!}" : ""}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (result.patientGender != null || (result.previousTreatments != null && result.previousTreatments!.isNotEmpty))
                                Text(
                                  'Gender: ${result.patientGender ?? "Not specified"}${result.previousTreatments != null && result.previousTreatments!.isNotEmpty ? " • Prev Tx: ${result.previousTreatments!.join(', ')}" : ""}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // Scores Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _buildScoreCard(
                        title: 'BSA Score',
                        value: '${result.bsa.bsaTotal.toStringAsFixed(1)}%',
                        subtitle: result.bsa.severity,
                        color: AppColors.primaryBlue,
                        bgColor: AppColors.primaryBlueLight,
                      ),
                      _buildScoreCard(
                        title: 'PASI Score',
                        value: result.pasi.score.toStringAsFixed(1),
                        subtitle: result.pasi.severityCategory,
                        color: AppColors.accentGreen,
                        bgColor: AppColors.accentGreenLight,
                      ),
                      _buildScoreCard(
                        title: 'NAPSI / 80',
                        value: '${result.napsi.totalScore}',
                        subtitle: 'Matrix: ${result.napsi.matrixTotal} | Bed: ${result.napsi.bedTotal}',
                        color: AppColors.accentPurple,
                        bgColor: AppColors.accentPurpleLight,
                      ),
                      _buildScoreCard(
                        title: 'Comorbidities',
                        value: '${result.comorbidity.totalCount} Risk(s)',
                        subtitle: '13 Categories Screened',
                        color: AppColors.accentOrange,
                        bgColor: AppColors.accentOrangeLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // PASI Reduction Targets
                  const Text(
                    'PASI Reduction Targets',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTargetItem('PASI 50 Goal', result.pasi.pasi50.toStringAsFixed(1)),
                        _buildTargetItem('PASI 75 Goal', result.pasi.pasi75.toStringAsFixed(1)),
                        _buildTargetItem('PASI 90 Goal', result.pasi.pasi90.toStringAsFixed(1)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // PDF Document Status Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(CupertinoIcons.doc_text, color: AppColors.error, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Clinical Assessment Report Ready',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Standardized AEDV Spanish Psoriasis Group Protocol 2026 report compiled.',
                                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => _shareOrOpenPdf(context),
                                icon: const Icon(CupertinoIcons.doc_text_fill, size: 16),
                                label: const Text('View / Open PDF', style: TextStyle(fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accentGreen,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => _shareOrOpenPdf(context),
                                icon: const Icon(CupertinoIcons.share, size: 16),
                                label: const Text('Share PDF File', style: TextStyle(fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryBlue,
          ),
        ),
      ],
    );
  }
}
