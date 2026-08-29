import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../models/business_report.dart';
import '../providers/business_plan_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class PdfReportScreen extends StatelessWidget {
  const PdfReportScreen({super.key});

  Future<Uint8List> _buildPdf(BusinessPlanProvider plan) async {
    final report = plan.aiReport;
    final document = pw.Document();

    // Falls back to the provider's rule-of-thumb text only if no AI report
    // was generated (e.g. PDF opened without going through analysis).
    final demand = report != null ? '${report.demandLevel} — ${report.demandSummary}' : plan.demandAssessment;
    final competition = report != null ? '${report.competitionLevel} — ${report.competitionSummary}' : plan.competitionAssessment;
    final profitPotential = report != null ? '${report.profitPotentialStars} / 5' : 'Strong';
    final pricing = report?.pricingStrategy ?? plan.pricingRecommendation;
    final loanScheme = report?.recommendedLoanScheme ?? 'Mudra Yojana (Shishu)';
    final nextStep = report?.nextStepRecommendation ?? plan.nextStepRecommendation;
    final risk = report?.riskMitigation ?? plan.riskMitigation;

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
              ['Demand', demand],
              ['Competition', competition],
              ['Profit Potential', profitPotential],
              ['Pricing Strategy', pricing],
              ['Recommended Loan Scheme', loanScheme],
              ['Monthly Income', 'INR ${plan.monthlyIncome}'],
              ['Savings', 'INR ${plan.savings}'],
              ['Phone', plan.phoneNumber],
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Text('Recommended next step', style: pw.TextStyle(fontSize: 16)),
          pw.Text(nextStep),
          pw.SizedBox(height: 16),
          pw.Text('Risks and mitigation', style: pw.TextStyle(fontSize: 16)),
          pw.Bullet(text: risk),
          if (report != null) ...[
            pw.SizedBox(height: 16),
            pw.Text('Strengths', style: pw.TextStyle(fontSize: 16)),
            ...report.swotStrengths.map((s) => pw.Bullet(text: s)),
            pw.SizedBox(height: 16),
            pw.Text('Risks to watch', style: pw.TextStyle(fontSize: 16)),
            ...report.swotRisks.map((s) => pw.Bullet(text: s)),
          ],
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
    final BusinessReport? report = plan.aiReport;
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
                  _SummaryRow(label: uiText(context, 'Demand'), value: report?.demandLevel ?? plan.demandAssessment),
                  _SummaryRow(label: uiText(context, 'Competition'), value: report?.competitionLevel ?? plan.competitionAssessment),
                  _SummaryRow(label: 'Monthly Income', value: 'INR ${plan.monthlyIncome}'),
                  _SummaryRow(label: uiText(context, 'Pricing Strategy'), value: report?.pricingStrategy ?? plan.pricingRecommendation),
                  _SummaryRow(label: 'Eligible Loan', value: report?.recommendedLoanScheme ?? 'Mudra Yojana (Shishu)'),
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
