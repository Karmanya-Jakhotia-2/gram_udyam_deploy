import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class EmiPlanScreen extends StatelessWidget {
  const EmiPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text(uiText(context, 'EMI & Repayment Plan'), style: AppText.headlineMd),
            const SizedBox(height: 4),
            Text('Review your monthly commitment and schedule.', style: AppText.bodyMd),
            const SizedBox(height: 16),
            GramCard(
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over, color: AppColors.tertiary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Explain this to me', style: AppText.labelLg),
                        Text('Tap to hear a simple audio breakdown',
                            style: AppText.bodyMd.copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_circle, color: AppColors.primary, size: 32),
                    onPressed: () => context.read<VoiceService>().speakWithSarvam(
                          'There is a 6 month moratorium before your EMI starts. Your EMI '
                          'begins in month 7 and will be due on the 5th of every active month.',
                          speechCode: context.read<LocaleProvider>().language.speechCode,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(uiText(context, 'Payment Timeline'), style: AppText.headlineMd.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            GramCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(children: const [
                    Icon(Icons.bedtime, color: AppColors.tertiary),
                    SizedBox(height: 4),
                    Text('6 months\nmoratorium', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                  ]),
                  Column(children: const [
                    Icon(Icons.payments, color: AppColors.primary),
                    SizedBox(height: 4),
                    Text('EMI starts\nmonth 7', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(uiText(context, 'Upcoming Schedule'), style: AppText.headlineMd.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            GramCard(
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Your EMI will be due on the 5th of every active month.',
                        style: AppText.bodyMd),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(3, (i) {
                final labels = ['5th', '5th', '5th'];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                    child: GramCard(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          Text('${uiText(context, 'Month')} ${i + 7}', style: AppText.bodyMd.copyWith(fontSize: 12)),
                          Text(labels[i], style: AppText.headlineMd.copyWith(fontSize: 18)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            GramPrimaryButton(
              label: uiText(context, 'I AGREE'),
              trailingIcon: Icons.check_circle,
              onPressed: () => Navigator.of(context).pushNamed('/summary-plan'),
            ),
          ],
        ),
      ),
    );
  }
}
