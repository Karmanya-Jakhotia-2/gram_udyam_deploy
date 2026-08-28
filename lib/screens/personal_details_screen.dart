import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/business_plan_provider.dart';
import '../l10n/ui_text.dart';
import '../services/api_client.dart';
import '../services/voice_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _income = TextEditingController();
  final _aadhaar = TextEditingController();
  final _phone = TextEditingController();
  final _debt = TextEditingController();

  bool _extracting = false;
  String? _lastHeard;

  @override
  void initState() {
    super.initState();
    // Greet the user as soon as they land on this screen, in their chosen
    // language, and tell them they can speak everything at once.
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakGreeting());
  }

  @override
  void dispose() {
    _income.dispose();
    _aadhaar.dispose();
    _phone.dispose();
    _debt.dispose();
    super.dispose();
  }

  String _greetingFor(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.hindi:
        return 'अपनी जानकारी भरें। बड़े माइक बटन को दबाकर आप अपनी सारी जानकारी एक साथ बोल सकते हैं, मैं फॉर्म खुद भर दूंगा।';
      case AppLanguage.marathi:
        return 'तुमची माहिती भरा. मोठ्या माइक बटणावर दाबून तुम्ही तुमची सर्व माहिती एकत्र सांगू शकता, मी फॉर्म आपोआप भरून देईन.';
      case AppLanguage.english:
        return 'Please fill in your details. Tap the big microphone button and speak all your details together — I will fill the form for you.';
    }
  }

  String _filledMessageFor(AppLanguage lang, int count) {
    if (count == 0) {
      switch (lang) {
        case AppLanguage.hindi:
          return 'माफ़ कीजिए, मुझे कोई जानकारी समझ नहीं आई। कृपया दोबारा बोलें।';
        case AppLanguage.marathi:
          return 'माफ करा, मला काही माहिती समजली नाही. कृपया पुन्हा सांगा.';
        case AppLanguage.english:
          return "Sorry, I couldn't understand any details. Please try again.";
      }
    }
    switch (lang) {
      case AppLanguage.hindi:
        return 'ठीक है, मैंने आपकी जानकारी भर दी है। कृपया जाँच लें।';
      case AppLanguage.marathi:
        return 'ठीक आहे, मी तुमची माहिती भरली आहे. कृपया तपासा.';
      case AppLanguage.english:
        return "Done — I've filled in your details. Please check them.";
    }
  }

  Future<void> _speakGreeting() async {
    if (!mounted) return;
    final lang = context.read<LocaleProvider>().language;
    final voice = context.read<VoiceService>();
    await voice.speak(_greetingFor(lang), speechCode: lang.speechCode);
  }

  void _applyExtractedFields(Map<String, dynamic> data) {
    setState(() {
      if (data['monthly_income'] != null) {
        _income.text = _digits(data['monthly_income']);
      }
      if (data['aadhaar_number'] != null) {
        _aadhaar.text = _digits(data['aadhaar_number']);
      }
      if (data['phone_number'] != null) {
        _phone.text = _digits(data['phone_number']);
      }
      if (data['existing_debt'] != null) {
        _debt.text = _digits(data['existing_debt']);
      }
    });
    context.read<BusinessPlanProvider>().updatePersonal(
          monthlyIncome: _income.text,
          aadhaarNumber: _aadhaar.text,
          phoneNumber: _phone.text,
          existingDebt: _debt.text,
        );
  }

  String _digits(Object value) => value.toString().replaceAll(RegExp(r'\D'), '');

  Future<void> _complete(BuildContext context) async {
    final plan = context.read<BusinessPlanProvider>();
    final aadhaarDigits = _aadhaar.text.replaceAll(RegExp(r'\D'), '');
    final lastFour = aadhaarDigits.length >= 4
        ? aadhaarDigits.substring(aadhaarDigits.length - 4)
        : aadhaarDigits;
    plan.setAadharLastFour(lastFour);
    plan.updatePersonal(
      monthlyIncome: _income.text,
      aadhaarNumber: lastFour,
      phoneNumber: _phone.text.replaceAll(RegExp(r'\D'), ''),
      existingDebt: _debt.text,
    );
    final missing = <String>[];
    if (_income.text.trim().isEmpty) missing.add('monthly income');
    if (!RegExp(r'^\d{4}$').hasMatch(plan.aadharLastFour)) {
      missing.add('Aadhaar last four digits');
    }
    if (!RegExp(r'^\d{10}$').hasMatch(_phone.text.replaceAll(RegExp(r'\D'), ''))) {
      missing.add('10 digit phone number');
    }
    if (missing.isNotEmpty) {
      final lang = context.read<LocaleProvider>().language;
      final message = 'Please provide your ${missing.join(', ')} before continuing.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      await context.read<VoiceService>().speak(message, speechCode: lang.speechCode);
      return;
    }
    Navigator.of(context).pushNamed('/ai-analysis');
  }

  /// Main "speak all your details" flow:
  ///  1. Listen (on-device STT via VoiceService, same engine used elsewhere).
  ///  2. Send the raw transcript + the fields we want to Gemini
  ///     (backend's /api/voice/extract).
  ///  3. Fill whichever controllers Gemini could confidently extract.
  ///  4. Speak a short confirmation back to the user.
  Future<void> _handleSpeakAll(BuildContext context) async {
    final voice = context.read<VoiceService>();
    final apiClient = context.read<ApiClient>();
    final lang = context.read<LocaleProvider>().language;

    if (voice.state == VoiceState.listening) {
      await voice.stopListening();
      return;
    }

    final ok = await voice.init();
    if (!ok) {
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
        if (transcript.trim().isEmpty) return;
        if (mounted) setState(() => _lastHeard = transcript);

        setState(() => _extracting = true);
        try {
          final data = await apiClient.extractStructuredIntake(
            applicationId: context.read<BusinessPlanProvider>().applicationId,
            transcript: transcript,
          );
          _applyStructuredFields(data);
          if (context.mounted) {
            await voice.speak(_filledMessageFor(lang, data.length), speechCode: lang.speechCode);
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not process your voice: $e')),
            );
          }
        } finally {
          if (mounted) setState(() => _extracting = false);
        }
      },
    );

    if (voice.state == VoiceState.error && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(voice.lastError ?? 'Voice input failed')),
      );
    }
  }

  void _applyStructuredFields(Map<String, dynamic> data) {
    final page = data['page_2'] as Map<String, dynamic>? ?? {};
    final fields = <String, dynamic>{
      'monthly_income': (page['monthly_income'] as Map<String, dynamic>?)?['value'],
      'phone_number': (page['mobile_number'] as Map<String, dynamic>?)?['value'],
      'existing_debt': (page['debt'] as Map<String, dynamic>?)?['value'],
    };
    _applyExtractedFields(fields);
    final aadhaar = (page['aadhar_number'] as Map<String, dynamic>?)?['value'];
    if (aadhaar != null && _aadhaar.text.trim().isEmpty) {
      setState(() => _aadhaar.text = aadhaar.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceService>();
    final listening = voice.state == VoiceState.listening;
    final busy = listening || _extracting;

    return Scaffold(
      appBar: const GramTopBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          children: [
            Text(uiText(context, 'Personal Details'), style: AppText.headlineMd),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.tertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                      uiText(context, 'Please provide your monthly income and identity details.'),
                      style: AppText.bodyMd),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SpeakAllCard(
              busy: busy,
              listening: listening,
              extracting: _extracting,
              lastHeard: _lastHeard,
              onTap: () => _handleSpeakAll(context),
            ),
            const SizedBox(height: 24),
            _LabeledMicField(
              label: uiText(context, 'Monthly Income (₹)'),
              icon: Icons.account_balance_wallet,
              controller: _income,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _LabeledMicField(
              label: uiText(context, 'Aadhaar Number'),
              icon: Icons.badge,
              controller: _aadhaar,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _LabeledMicField(
              label: uiText(context, 'Phone Number (for Auth)'),
              icon: Icons.phone_iphone,
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            _LabeledMicField(
              label: uiText(context, 'Existing Debt (₹)'),
              icon: Icons.money_off,
              controller: _debt,
              keyboardType: TextInputType.number,
              trailingTag: 'Optional',
            ),
            const SizedBox(height: 28),
            GramPrimaryButton(
              label: uiText(context, 'COMPLETE'),
              trailingIcon: Icons.check_circle,
              onPressed: () => _complete(context),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GramBottomNav(),
    );
  }
}

/// Big "speak everything at once" card. Tap once to start listening; tap
/// again (or wait for the sentence to finish) to send it to Gemini for
/// extraction. Shows the raw transcript underneath once heard, so users can
/// see what was understood before checking the filled fields below.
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
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: extracting
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(
                        listening ? Icons.mic : Icons.mic_none,
                        size: 28,
                        color: listening ? Colors.red : AppColors.onSecondaryContainer,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(uiText(context, 'Speak all your details'), style: AppText.labelLg),
                    const SizedBox(height: 2),
                    Text(
                      extracting
                          ? 'Filling the form…'
                          : listening
                              ? 'Listening…'
                              : 'e.g. "Mera income pandrah hazaar hai, phone number..."',
                      style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ],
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
          if (lastHeard != null && lastHeard!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Heard: "$lastHeard"',
                style: AppText.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant, fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }
}

class _LabeledMicField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? trailingTag;

  const _LabeledMicField({
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType,
    this.trailingTag,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppText.labelLg),
            if (trailingTag != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(trailingTag!,
                    style: AppText.labelLg.copyWith(
                        fontSize: 11, color: AppColors.onSurfaceVariant)),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
              onChanged: (value) {
                if (icon == Icons.badge) {
                  final digits = value.replaceAll(RegExp(r'\D'), '');
                  context.read<BusinessPlanProvider>().setAadharLastFour(
                    digits.length >= 4 ? digits.substring(digits.length - 4) : digits,
                  );
                }
              },
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.onSurfaceVariant),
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
        ),
      ],
    );
  }
}
