import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/business_plan_provider.dart';
import '../l10n/ui_text.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.containerPadding, vertical: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                children: [
                  const SizedBox(height: 16),
                  Text('GramUdyam', style: AppText.display),
                  const SizedBox(height: 4),
                  Text(uiText(context, 'Your business advisor.'),
                      style: AppText.bodyMd, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  const IconIllustration(icon: Icons.storefront, size: 220),
                  const SizedBox(height: 24),
                  Text(uiText(context, 'Choose your language'),
                      style: AppText.labelLg.copyWith(color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(AppLanguage.values.length, (i) {
                      final lang = AppLanguage.values[i];
                      final selected = lang == localeProvider.language;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: i == AppLanguage.values.length - 1 ? 0 : 12),
                          child: SizedBox(
                            height: AppSpacing.touchTargetMin,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor:
                                    selected ? AppColors.primary : AppColors.surfaceContainerHighest,
                                foregroundColor:
                                    selected ? AppColors.onPrimary : AppColors.onSurface,
                                side: BorderSide(
                                  color: selected ? AppColors.primary : AppColors.outlineVariant,
                                  width: selected ? 2 : 1,
                                ),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                              ),
                              onPressed: () =>
                                  context.read<LocaleProvider>().setLanguage(lang),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  lang.displayName,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: AppText.labelLg.copyWith(
                                    color: selected ? AppColors.onPrimary : AppColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 32),
                  TextButton(
                    onPressed: () {
                      context.read<BusinessPlanProvider>().startAnotherBusiness();
                      Navigator.of(context).pushNamed('/business-savings');
                    },
                    child: Text(uiText(context, 'Type instead'),
                        style: AppText.labelLg.copyWith(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline)),
                  ),
                  const SizedBox(height: 8),
                  GramOutlineButton(
                    label: uiText(context, 'I already have a business'),
                    onPressed: () => Navigator.of(context)
                        .pushNamedAndRemoveUntil('/my-businesses', (r) => false),
                  ),
                  const SizedBox(height: 8),
                ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
