import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/business_plan_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/ui_text.dart';

class MyBusinessesScreen extends StatelessWidget {
  const MyBusinessesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<BusinessPlanProvider>();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => showVoiceSnack(context, 'Menu'),
          ),
        ),
        title: Text('GramUdyam', style: AppText.headlineMd.copyWith(color: AppColors.primary)),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.containerPadding),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(uiText(context, 'My Businesses'), style: AppText.headlineMd),
                    ),
                    if (plan.businesses.isEmpty) ...[
                      const SizedBox(height: 40),
                      const IconIllustration(icon: Icons.storefront, size: 140),
                      const SizedBox(height: 20),
                      Text(
                        "You haven't added any businesses yet. Complete a business plan to see it here.",
                        style: AppText.bodyMd,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                    ] else ...[
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Switch to Existing Business', style: AppText.labelLg),
                      ),
                      const SizedBox(height: 8),
                      ...plan.businesses.map((business) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GramCard(
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                leading: const Icon(Icons.storefront, color: AppColors.primary),
                                title: Text(business.business, style: AppText.labelLg),
                                subtitle: Text(business.village, style: AppText.bodyMd),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  plan.selectBusiness(business);
                                  Navigator.of(context).pushNamed('/summary-plan');
                                },
                              ),
                            ),
                          )),
                      const SizedBox(height: 16),
                    ],
                    GramPrimaryButton(
                      label: plan.businesses.isEmpty ? uiText(context, 'Start New Plan') : '+ Add Another Business',
                      leadingIcon: Icons.add_circle,
                      onPressed: () {
                        plan.startAnotherBusiness();
                        Navigator.of(context).pushNamed('/welcome');
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const GramBottomNav(),
    );
  }
}
