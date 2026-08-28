import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class FeasibilityReportScreen extends StatelessWidget {
  const FeasibilityReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GramTopBar(title: uiText(context, 'Your Business Report'), showBack: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            _ReportCard(
              icon: Icons.trending_up,
              title: uiText(context, 'Demand'),
              value: 'High',
            ),
            const SizedBox(height: 12),
            _ReportCard(
              icon: Icons.storefront,
              title: uiText(context, 'Competition'),
              value: 'Low',
              subtitle: '2 similar shops nearby',
            ),
            const SizedBox(height: 12),
            GramCard(
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(uiText(context, 'Profit Potential'), style: AppText.labelLg)),
                  Row(
                    children: List.generate(5, (i) {
                      return Icon(
                        i < 4 ? Icons.star : Icons.star_outline,
                        color: AppColors.secondaryContainer,
                        size: 20,
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _ReportCard(
              icon: Icons.sell,
              title: uiText(context, 'Pricing Strategy'),
              value: 'Standard market rates recommended',
              valueStyle: AppText.bodyMd,
            ),
            const SizedBox(height: 24),
            GramOutlineButton(
              label: uiText(context, 'Listen to Report'),
              leadingIcon: Icons.volume_up,
              onPressed: () => context.read<VoiceService>().speakWithSarvam(
                    'Demand is high. Competition is low, with 2 similar shops nearby. '
                    'Profit potential is strong. We recommend standard market pricing.',
                    speechCode: context.read<LocaleProvider>().language.speechCode,
                  ),
            ),
            const SizedBox(height: 12),
            GramOutlineButton(
              label: uiText(context, 'View PDF Report'),
              leadingIcon: Icons.picture_as_pdf,
              onPressed: () => Navigator.of(context).pushNamed('/pdf-report'),
            ),
            const SizedBox(height: 12),
            GramPrimaryButton(
              label: uiText(context, 'CONTINUE'),
              trailingIcon: Icons.arrow_forward,
              onPressed: () => Navigator.of(context).pushNamed('/project-cost-decision'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final TextStyle? valueStyle;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return GramCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.labelLg),
                const SizedBox(height: 4),
                Text(value,
                    style: valueStyle ??
                        AppText.headlineMd.copyWith(fontSize: 20, color: AppColors.primary)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppText.bodyMd.copyWith(fontSize: 14)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
