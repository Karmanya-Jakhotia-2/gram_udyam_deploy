import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/business_plan_provider.dart';
import '../services/api_client.dart';
import '../services/voice_service.dart';
import '../l10n/ui_text.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BusinessSavingsScreen extends StatefulWidget {
  const BusinessSavingsScreen({super.key});

  @override
  State<BusinessSavingsScreen> createState() => _BusinessSavingsScreenState();
}

class _BusinessSavingsScreenState extends State<BusinessSavingsScreen> {
  final _village = TextEditingController();
  final _savings = TextEditingController();
  final _custom = TextEditingController();
  int? _selectedBusiness;
  bool _appliedRouteArgs = false;
  bool _extracting = false;
  String? _lastHeard;

  final _businesses = const [
    (Icons.agriculture, 'Dairy'),
    (Icons.checkroom, 'Tailoring'),
    (Icons.storefront, 'Grocery Shop'),
    (Icons.pets, 'Livestock'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Text spoken on the welcome screen's "TAP TO SPEAK" mic arrives here as
    // the route argument (see WelcomeScreen._handleMicTap) — drop it into
    // the "specify your business" field so it's not silently discarded.
    if (!_appliedRouteArgs) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String && args.trim().isNotEmpty) {
        _custom.text = args.trim();
        WidgetsBinding.instance.addPostFrameCallback((_) => _extractVoiceDetails(args));
      }
      _appliedRouteArgs = true;
    }
  }

  Future<void> _extractVoiceDetails(String transcript) async {
    try {
      final plan = context.read<BusinessPlanProvider>();
      final data = await context.read<ApiClient>().extractStructuredIntake(
        applicationId: plan.applicationId,
        transcript: transcript,
      );
      final page = data['page_1'] as Map<String, dynamic>? ?? {};
      if (!mounted) return;
      setState(() {
        final village = (page['village'] as Map<String, dynamic>?)?['value'];
        final savings = (page['my_savings'] as Map<String, dynamic>?)?['value'];
        final businessValue = (page['business'] as Map<String, dynamic>?)?['value'];
        if (_village.text.trim().isEmpty && village != null) _village.text = village.toString();
        if (_savings.text.trim().isEmpty && savings != null) _savings.text = savings.toString();
        if (_custom.text.trim().isEmpty && businessValue != null) _custom.text = businessValue.toString();
        if (businessValue != null) {
          final business = businessValue.toString().toLowerCase();
          final selected = _businesses.indexWhere((item) => item.$2.toLowerCase() == business);
          if (selected >= 0) _selectedBusiness = selected;
        }
      });
    } catch (_) {
      // The transcript remains in the business field if Gemini is not configured yet.
    }
  }

  Future<void> _handleSpeakAll(BuildContext context) async {
    final voice = context.read<VoiceService>();
    final lang = context.read<LocaleProvider>().language;
    if (voice.state == VoiceState.listening) {
      await voice.stopListening();
      return;
    }
    if (!await voice.init()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Voice input is not available on this device')),
        );
      }
      return;
    }
    await voice.startListening(
      speechCode: lang.speechCode,
      onResult: (transcript) async {
        if (transcript.trim().isEmpty || !mounted) return;
        setState(() {
          _lastHeard = transcript;
          _extracting = true;
        });
        await _extractVoiceDetails(transcript);
        if (mounted) setState(() => _extracting = false);
      },
    );

    if (voice.state == VoiceState.error && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(voice.lastError ?? 'Voice input failed')),
      );
    }
  }

  @override
  void dispose() {
    _village.dispose();
    _savings.dispose();
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<BusinessPlanProvider>();
    final voice = context.watch<VoiceService>();
    final listening = voice.state == VoiceState.listening;
    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Row(
              children: [
                const Icon(Icons.record_voice_over, color: AppColors.tertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(uiText(context, 'Please tell us your village and business idea.'),
                      style: AppText.bodyMd),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SpeakAllCard(
              busy: listening || _extracting,
              listening: listening,
              extracting: _extracting,
              lastHeard: _lastHeard,
              onTap: () => _handleSpeakAll(context),
            ),
            const SizedBox(height: 20),
            Text(uiText(context, 'Basic Information'), style: AppText.headlineMd),
            const SizedBox(height: 16),
            _FieldLabel(uiText(context, 'My Village / District')),
            _MicField(controller: _village, hint: 'e.g. Wardha, Maharashtra'),
            const SizedBox(height: 16),
            _FieldLabel(uiText(context, 'My Savings (₹)')),
            _MicField(controller: _savings, hint: 'e.g. 100000', keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _FieldLabel(uiText(context, 'Choose Business')),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.4,
              children: List.generate(_businesses.length, (i) {
                final selected = _selectedBusiness == i;
                final (icon, label) = _businesses[i];
                return InkWell(
                  onTap: () => setState(() => _selectedBusiness = i),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryContainer.withOpacity(0.15)
                          : AppColors.surfaceContainerLowest,
                      border: Border.all(
                          color: selected ? AppColors.primary : AppColors.outlineVariant,
                          width: selected ? 2 : 1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(icon, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Flexible(child: Text(label, style: AppText.labelLg)),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            _FieldLabel(uiText(context, 'Please specify your business')),
            _MicField(controller: _custom, hint: 'Optional — if not listed above'),
            const SizedBox(height: 28),
            GramPrimaryButton(
              label: uiText(context, 'NEXT'),
              trailingIcon: Icons.arrow_forward,
              onPressed: () async {
                final business = _selectedBusiness == null
                    ? _custom.text.trim()
                    : _businesses[_selectedBusiness!].$2;
                plan.updateBusiness(
                  village: _village.text,
                  savings: _savings.text,
                  business: business,
                );
                if (!plan.hasRequiredBusinessDetails) {
                  const message = 'Please provide your village, savings, and business idea before continuing.';
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(message)),
                  );
                  final lang = context.read<LocaleProvider>().language;
                  await context.read<VoiceService>().speak(message, speechCode: lang.speechCode);
                  return;
                }
                if (context.mounted) Navigator.of(context).pushNamed('/personal-details');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeakAllCard extends StatelessWidget {
  final bool busy;
  final bool listening;
  final bool extracting;
  final String? lastHeard;
  final VoidCallback onTap;

  const _SpeakAllCard({
    required this.busy,
    required this.listening,
    required this.extracting,
    required this.lastHeard,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GramCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(listening ? Icons.mic : Icons.mic_none,
                  size: 32, color: listening ? Colors.red : AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  extracting
                      ? 'Filling your business information…'
                      : 'Speak village, savings, and business in one sentence',
                  style: AppText.labelLg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GramPrimaryButton(
            label: listening ? 'STOP' : 'TAP TO SPEAK',
            leadingIcon: listening ? Icons.stop : Icons.mic,
            onPressed: busy && !listening ? () {} : onTap,
          ),
          if (lastHeard != null) ...[
            const SizedBox(height: 8),
            Text('Heard: "$lastHeard"', style: AppText.bodyMd.copyWith(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: AppText.labelLg),
      );
}

class _MicField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  const _MicField({required this.controller, required this.hint, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
      ),
    );
  }
}
