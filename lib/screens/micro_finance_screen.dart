import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MicroFinanceScreen extends StatelessWidget {
  const MicroFinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text('MICRO FINANCE SCHEME',
                style: AppText.labelLg.copyWith(
                    color: AppColors.secondary, letterSpacing: 1)),
            const SizedBox(height: 4),
            Text('Gram Micro Loan', style: AppText.headlineLg),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: const [
                _StatTile(icon: Icons.payments, label: 'Interest Rate', value: '6.5%'),
                _StatTile(icon: Icons.account_balance_wallet, label: 'Max Loan', value: '₹1.26 Lakh'),
                _StatTile(icon: Icons.calendar_month, label: 'Tenure', value: '3 Years'),
                _StatTile(icon: Icons.pause_circle, label: 'Free Months', value: '3 Months'),
              ],
            ),
            const SizedBox(height: 24),
            GramOutlineButton(
              label: 'Explain this scheme',
              leadingIcon: Icons.volume_up,
              onPressed: () => context.read<VoiceService>().speakWithSarvam(
                    'Gram Micro Loan scheme: 6 and a half percent interest rate, maximum '
                    'loan of 1 lakh 26 thousand rupees, 3 year tenure, and 3 free months '
                    'before repayment starts.',
                    speechCode: context.read<LocaleProvider>().language.speechCode,
                  ),
            ),
            const SizedBox(height: 12),
            GramPrimaryButton(
              label: 'CHOOSE THIS',
              leadingIcon: Icons.check_circle,
              onPressed: () => Navigator.of(context).pushNamed('/financial-calculation'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.read<VoiceService>().speakWithSarvam(
                    'I can help you understand this micro finance scheme. The interest rate is 6.5 percent, with a three year repayment period and three free months.',
                    speechCode: context.read<LocaleProvider>().language.speechCode,
                  ),
              icon: const Icon(Icons.record_voice_over, color: AppColors.tertiary),
              label: Text('Help', style: AppText.labelLg.copyWith(color: AppColors.tertiary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return GramCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 6),
          Text(label,
              style: AppText.bodyMd.copyWith(fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(value,
              style: AppText.headlineMd.copyWith(fontSize: 16, color: AppColors.primary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
