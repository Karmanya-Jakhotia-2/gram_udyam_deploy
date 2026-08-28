import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/business_plan_provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../l10n/ui_text.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ApplySupportScreen extends StatelessWidget {
  const ApplySupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text(uiText(context, 'Next Steps'), style: AppText.headlineMd),
            const SizedBox(height: 4),
            Text('Follow this checklist to complete your application.', style: AppText.bodyMd),
            const SizedBox(height: 20),
            const _StepTile(
              icon: Icons.location_on,
              title: '1. Go to Gram Panchayat',
              subtitle: 'Visit your local office during working hours.',
            ),
            _StepTile(
              icon: Icons.badge,
              title: '2. Show your Plan ID',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('GU-567', style: AppText.labelLg.copyWith(color: AppColors.primary)),
                  IconButton(
                    icon: const Icon(Icons.content_copy, size: 18),
                    onPressed: () => showVoiceSnack(context, 'Plan ID copied.'),
                  ),
                ],
              ),
            ),
            const _StepTile(
              icon: Icons.edit_document,
              title: '3. Sign the application',
              subtitle: 'Review the details with the officer and sign.',
            ),
            const SizedBox(height: 16),
            GramCard(
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over, color: AppColors.secondaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: AppText.bodyMd.copyWith(fontSize: 14),
                        children: const [
                          TextSpan(text: 'Click the '),
                          TextSpan(
                            text: 'orange help button',
                            style: TextStyle(color: AppColors.secondaryContainer, fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: ' below if you need an assistant to call you.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: () => showVoiceSnack(context, 'Requesting a callback…'),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent, size: 32, color: AppColors.onSecondaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 24),
            GramPrimaryButton(
              label: uiText(context, 'I AM READY'),
              trailingIcon: Icons.arrow_forward,
              onPressed: () async {
                final plan = context.read<BusinessPlanProvider>();
                final missing = <String>[];
                if (!plan.hasRequiredBusinessDetails) missing.add('business details');
                if (!plan.hasRequiredPersonalDetails) missing.add('personal details');
                for (final document in const [
                  ('aadhaar', 'Aadhaar Card'),
                  ('bank_passbook', 'Bank Passbook'),
                  ('residence_proof', 'Village Residence Proof'),
                ]) {
                  if (!plan.hasDocument(document.$1)) missing.add(document.$2);
                }
                if (missing.isNotEmpty) {
                  final message = 'You have not submitted ${missing.join(', ')}.';
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                  await context.read<VoiceService>().speak(
                        message,
                        speechCode: context.read<LocaleProvider>().language.speechCode,
                      );
                  return;
                }
                await plan.saveCurrentBusiness();
                Navigator.of(context).pushNamed('/success');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const _StepTile({required this.icon, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GramCard(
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
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: AppText.bodyMd.copyWith(fontSize: 14)),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
