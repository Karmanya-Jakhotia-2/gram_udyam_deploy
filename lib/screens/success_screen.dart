import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          child: Column(
            children: [
              const Spacer(),
              const IconIllustration(
                icon: Icons.workspace_premium,
                size: 160,
                background: Color(0x332E7D32),
              ),
              const SizedBox(height: 24),
              Text(uiText(context, 'Your Business Journey Starts Here!'),
                  style: AppText.headlineLg, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(uiText(context, 'Best of luck for your shop!'), style: AppText.bodyMd, textAlign: TextAlign.center),
              const Spacer(),
              GramOutlineButton(
                label: 'Play Guidance',
                leadingIcon: Icons.volume_up,
                onPressed: () => context.read<VoiceService>().speakWithSarvam(
                      'Congratulations! Your business journey starts here. Best of luck for your shop!',
                      speechCode: context.read<LocaleProvider>().language.speechCode,
                    ),
              ),
              const SizedBox(height: 12),
              GramPrimaryButton(
                label: uiText(context, 'GO TO MY BUSINESS HUB'),
                trailingIcon: Icons.arrow_forward,
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil('/my-businesses', (r) => false),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
