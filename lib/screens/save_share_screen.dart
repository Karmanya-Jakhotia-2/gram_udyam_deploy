import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/business_plan_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class SaveShareScreen extends StatelessWidget {
  const SaveShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const StepLabel(step: 10, total: 12),
              const Spacer(),
              const IconIllustration(icon: Icons.check_circle, size: 140),
              const SizedBox(height: 24),
              Text(uiText(context, 'Your plan is saved!'), style: AppText.headlineLg, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'Your personalized roadmap is ready. Share it with your family to keep everyone on the same page.',
                style: AppText.bodyMd,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              GramPrimaryButton(
                label: uiText(context, 'Save My Plan'),
                leadingIcon: Icons.save,
                onPressed: () async {
                  await context.read<BusinessPlanProvider>().saveCurrentBusiness();
                  if (context.mounted) showVoiceSnack(context, 'Plan saved.');
                },
              ),
              const SizedBox(height: 12),
              GramOutlineButton(
                label: uiText(context, 'Share on WhatsApp'),
                leadingIcon: Icons.share,
                borderColor: AppColors.secondaryContainer,
                foreground: AppColors.secondaryContainer,
                onPressed: () => showVoiceSnack(context, 'Opening WhatsApp…'),
              ),
              const SizedBox(height: 12),
              GramOutlineButton(
                label: uiText(context, 'Download PDF Report'),
                leadingIcon: Icons.download,
                borderColor: AppColors.outline,
                foreground: AppColors.onSurface,
                onPressed: () => Navigator.of(context).pushNamed('/pdf-report'),
              ),
              const SizedBox(height: 12),
              GramOutlineButton(
                label: 'View Setup',
                leadingIcon: Icons.dashboard,
                onPressed: () => Navigator.of(context).pushNamed('/summary-plan'),
              ),
              const SizedBox(height: 12),
              GramOutlineButton(
                label: 'Go to Home',
                leadingIcon: Icons.home,
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  '/my-businesses',
                  (route) => false,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
