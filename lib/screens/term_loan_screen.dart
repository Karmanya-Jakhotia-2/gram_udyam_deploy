import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class TermLoanScreen extends StatelessWidget {
  const TermLoanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text(uiText(context, 'TERM LOAN SCHEME'),
                style: AppText.labelLg.copyWith(color: AppColors.secondary, letterSpacing: 1)),
            const SizedBox(height: 4),
            Text(uiText(context, 'Business Expansion Loan'), style: AppText.headlineLg),
            const SizedBox(height: 16),
            GramCard(
              child: Row(
                children: [
                  const Icon(Icons.percent, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Interest: 8%',
                            style: AppText.headlineMd.copyWith(fontSize: 20)),
                        Text('Per Annum (Reducing Balance)',
                            style: AppText.bodyMd.copyWith(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GramOutlineButton(
              label: uiText(context, 'Explain this scheme'),
              leadingIcon: Icons.volume_up,
              trailingIcon: Icons.play_arrow,
              onPressed: () => context.read<VoiceService>().speakWithSarvam(
                    'Term loan scheme: 8 percent interest per annum on reducing balance. '
                    'Maximum loan amount is over 10 lakh rupees, with repayment tenure of '
                    'up to 7 years and 6 free months before repayment starts.',
                    speechCode: context.read<LocaleProvider>().language.speechCode,
                  ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: const [
                _StatTile(icon: Icons.account_balance_wallet, label: 'Max Loan Amount', value: '₹10 Lakh+'),
                _StatTile(icon: Icons.calendar_month, label: 'Repayment Tenure', value: 'Up to 7 Years'),
                _StatTile(icon: Icons.pause_circle, label: 'Free Months', value: '6 Months'),
              ],
            ),
            const SizedBox(height: 24),
            GramPrimaryButton(
              label: uiText(context, 'CHOOSE THIS'),
              trailingIcon: Icons.arrow_forward,
              onPressed: () => Navigator.of(context).pushNamed('/financial-calculation'),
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
