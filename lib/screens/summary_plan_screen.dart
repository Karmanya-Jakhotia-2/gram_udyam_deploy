import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/locale_provider.dart';
import '../providers/business_plan_provider.dart';
import '../l10n/ui_text.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SummaryPlanScreen extends StatelessWidget {
  const SummaryPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<BusinessPlanProvider>();
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text(uiText(context, 'My Business Plan'), style: AppText.headlineMd),
            const SizedBox(height: 4),
            Text(uiText(context, 'Review your action plan before finalizing.'), style: AppText.bodyMd),
            const SizedBox(height: 16),
            GramCard(
              child: Row(
                children: [
                  const Icon(Icons.agriculture, color: AppColors.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(plan.businessName, style: AppText.headlineMd.copyWith(fontSize: 18)),
                        Text('Business Category', style: AppText.bodyMd.copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GramCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Loan Amount', style: AppText.bodyMd.copyWith(fontSize: 13)),
                        Text('₹${plan.savings}',
                            style: AppText.headlineMd.copyWith(fontSize: 18, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GramCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly EMI', style: AppText.bodyMd.copyWith(fontSize: 13)),
                        Text('₹${plan.monthlyIncome.isEmpty ? '0' : plan.monthlyIncome}',
                            style: AppText.headlineMd.copyWith(fontSize: 18, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GramOutlineButton(
              label: 'Play full plan',
              leadingIcon: Icons.volume_up,
              onPressed: () => context.read<VoiceService>().speakWithSarvam(
                    'Your business plan: Dairy Farm. Loan amount is 9 lakh rupees, with a '
                    'monthly EMI of 15,500 rupees. You will need your Aadhaar card, bank '
                    'passbook, and village residence proof.',
                    speechCode: context.read<LocaleProvider>().language.speechCode,
                  ),
            ),
            const SizedBox(height: 20),
            Text(uiText(context, 'Documents Needed'), style: AppText.headlineMd.copyWith(fontSize: 18)),
            const SizedBox(height: 8),
            _DocRow(icon: Icons.badge, label: uiText(context, 'Aadhaar Card'), documentKey: 'aadhaar'),
            _DocRow(icon: Icons.account_balance, label: uiText(context, 'Bank Passbook'), documentKey: 'bank_passbook'),
            _DocRow(icon: Icons.home_work, label: uiText(context, 'Village Residence Proof'), documentKey: 'residence_proof'),
            const SizedBox(height: 24),
            GramPrimaryButton(
              label: 'NEXT',
              trailingIcon: Icons.arrow_forward,
              onPressed: () async {
                final missing = <String>[];
                for (final document in const [
                  ('aadhaar', 'Aadhaar Card'),
                  ('bank_passbook', 'Bank Passbook'),
                  ('residence_proof', 'Village Residence Proof'),
                ]) {
                  if (!plan.hasDocument(document.$1)) missing.add(document.$2);
                }
                if (missing.isNotEmpty) {
                  final message = 'Please upload ${missing.join(', ')} before continuing.';
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                  await context.read<VoiceService>().speak(
                        message,
                        speechCode: context.read<LocaleProvider>().language.speechCode,
                      );
                  return;
                }
                Navigator.of(context).pushNamed('/save-share');
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GramBottomNav(),
    );
  }
}

class _DocRow extends StatefulWidget {
  final IconData icon;
  final String label;
  final String documentKey;
  const _DocRow({required this.icon, required this.label, required this.documentKey});

  @override
  State<_DocRow> createState() => _DocRowState();
}

class _DocRowState extends State<_DocRow> {
  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
    );
    if (!mounted || result == null || result.files.single.name.isEmpty) return;
    context.read<BusinessPlanProvider>().setDocument(
          widget.documentKey,
          result.files.single.name,
        );
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<BusinessPlanProvider>();
    final filename = plan.uploadedDocuments[widget.documentKey];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GramCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Icon(filename == null ? Icons.upload_file : Icons.check_circle,
                color: filename == null ? AppColors.onSurfaceVariant : AppColors.primary),
            Icon(widget.icon, color: AppColors.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label, style: AppText.bodyMd),
                  if (filename != null)
                    Text(filename, style: AppText.bodyMd.copyWith(fontSize: 13)),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: _pickDocument,
              icon: Icon(filename == null ? Icons.upload : Icons.refresh, size: 18),
              label: Text(filename == null ? 'Upload' : 'Replace'),
            ),
          ],
        ),
      ),
    );
  }
}
