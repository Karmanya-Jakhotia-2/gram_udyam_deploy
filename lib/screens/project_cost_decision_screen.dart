import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class ProjectCostDecisionScreen extends StatelessWidget {
  const ProjectCostDecisionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(title: 'GramUdyam'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          child: Column(
            children: [
              const Spacer(),
              Text(uiText(context, 'Is your project within ₹1.40 Lakh?'),
                  style: AppText.headlineLg, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(uiText(context, 'This helps us find the best loan scheme for you.'),
                  style: AppText.bodyMd, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              GramPrimaryButton(
                label: uiText(context, 'YES · Smaller Scale'),
                leadingIcon: Icons.storefront,
                onPressed: () => Navigator.of(context).pushNamed('/micro-finance'),
              ),
              const SizedBox(height: 12),
              GramOutlineButton(
                label: uiText(context, 'NO · Larger Scale'),
                leadingIcon: Icons.domain,
                onPressed: () => Navigator.of(context).pushNamed('/term-loan'),
              ),
              const Spacer(),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: AppColors.secondary),
                    onPressed: () => context.read<VoiceService>().speakWithSarvam(
                          'Choose the smaller scale option if your project is within one lakh forty thousand rupees. Otherwise choose the larger scale option.',
                          speechCode: context.read<LocaleProvider>().language.speechCode,
                        ),
                  ),
                  Expanded(
                    child: Text('Tell me your choice...',
                        style: AppText.bodyMd.copyWith(fontSize: 14)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
