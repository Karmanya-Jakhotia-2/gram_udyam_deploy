import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../providers/business_plan_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class PdfReportScreen extends StatelessWidget {
  const PdfReportScreen({super.key});

  Future<Uint8List> _buildPdf(BusinessPlanProvider plan) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('GramUdyam Business Report'),
          ),
          pw.Text(plan.businessName, style: pw.TextStyle(fontSize: 22)),
          pw.Text(plan.location),
          pw.SizedBox(height: 24),
          pw.Table.fromTextArray(
            headers: ['Insight', 'Assessment'],
            data: [
              ['Demand', plan.demandAssessment],
              ['Competition', plan.competitionAssessment],
              ['Profit Potential', 'Strong'],
              ['Pricing Strategy', plan.pricingRecommendation],
              ['Monthly Income', 'INR ${plan.monthlyIncome}'],
              ['Savings', 'INR ${plan.savings}'],
              ['Phone', plan.phoneNumber],
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Text('Recommended next step', style: pw.TextStyle(fontSize: 16)),
          pw.Text(
            plan.nextStepRecommendation,
          ),
          pw.SizedBox(height: 16),
          pw.Text('Risks and mitigation', style: pw.TextStyle(fontSize: 16)),
          pw.Bullet(text: plan.riskMitigation),
        ],
      ),
    );
    return document.save();
  }

  Future<void> _viewPdf(BuildContext context) async {
    final plan = context.read<BusinessPlanProvider>();
    await Printing.layoutPdf(onLayout: (_) => _buildPdf(plan));
  }

  Future<void> _downloadPdf(BuildContext context) async {
    final bytes = await _buildPdf(context.read<BusinessPlanProvider>());
    await Printing.sharePdf(bytes: bytes, filename: 'gramudyam-business-report.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<BusinessPlanProvider>();
    return Scaffold(
      appBar: GramTopBar(title: uiText(context, 'Business Report PDF')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            GramCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.picture_as_pdf, size: 72, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(uiText(context, 'Your Business Report'), style: AppText.headlineMd, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(
                    '${plan.businessName}\n${plan.location}',
                    style: AppText.bodyMd,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _SummaryRow(label: uiText(context, 'Demand'), value: plan.demandAssessment),
                  _SummaryRow(label: uiText(context, 'Competition'), value: plan.competitionAssessment),
                  _SummaryRow(label: 'Monthly Income', value: 'INR ${plan.monthlyIncome}'),
                  _SummaryRow(label: uiText(context, 'Pricing Strategy'), value: plan.pricingRecommendation),
                  _SummaryRow(label: 'Eligible Loan', value: 'Mudra Yojana (Shishu)'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GramPrimaryButton(
              label: uiText(context, 'View PDF'),
              leadingIcon: Icons.visibility,
              onPressed: () => _viewPdf(context),
            ),
            const SizedBox(height: 12),
            GramOutlineButton(
              label: uiText(context, 'Download PDF'),
              leadingIcon: Icons.download,
              onPressed: () => _downloadPdf(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.labelLg)),
          Flexible(child: Text(value, style: AppText.bodyMd, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
