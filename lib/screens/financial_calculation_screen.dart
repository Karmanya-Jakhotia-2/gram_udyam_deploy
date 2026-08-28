import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class FinancialCalculationScreen extends StatelessWidget {
  const FinancialCalculationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text(uiText(context, 'Financial Breakdown'), style: AppText.headlineMd),
            const SizedBox(height: 4),
            Text('Here is the calculation for your upcoming project.',
                style: AppText.bodyMd),
            const SizedBox(height: 12),
            GramOutlineButton(
              label: 'Read to me',
              leadingIcon: Icons.volume_up,
              onPressed: () => context.read<VoiceService>().speakWithSarvam(
                    'Your project contribution covers 10 percent, which is 1 lakh rupees. The loan '
                    'needed is 90 percent, which is 9 lakh rupees. Total project cost is '
                    '10 lakh rupees.',
                    speechCode: context.read<LocaleProvider>().language.speechCode,
                  ),
            ),
            const SizedBox(height: 20),
            GramCard(
              child: Column(
                children: [
                  _Row(label: 'My Money (10%)', value: '₹1,00,000'),
                  const Divider(height: 24),
                  _Row(label: 'Loan Needed (90%)', value: '₹9,00,000'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GramCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Total Project', style: AppText.headlineMd.copyWith(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text('This is based on your savings of ₹1,00,000.',
                      style: AppText.bodyMd.copyWith(fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('₹10,00,000',
                      style: AppText.display.copyWith(fontSize: 28, color: AppColors.primary)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GramPrimaryButton(
              label: uiText(context, 'Confirm'),
              trailingIcon: Icons.check_circle,
              onPressed: () => Navigator.of(context).pushNamed('/emi-plan'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GramBottomNav(),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.bodyMd),
        Text(value, style: AppText.headlineMd.copyWith(fontSize: 18)),
      ],
    );
  }
}
