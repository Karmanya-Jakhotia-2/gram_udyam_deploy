import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/business_plan_provider.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AiAnalysisScreen extends StatefulWidget {
  const AiAnalysisScreen({super.key});

  @override
  State<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends State<AiAnalysisScreen> {
  int _stepDone = 1; // first item already checked, like the mock

  final _steps = const [
    'Checking Village Market',
    'Looking at Customers',
    'Checking Competition',
    'Finalizing Report',
  ];

  Timer? _timer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // Advances the step indicator while the real Gemini request is in
    // flight; stops itself once it reaches the last step so it never races
    // ahead of the actual network call.
    _timer = Timer.periodic(const Duration(milliseconds: 700), (t) {
      if (_stepDone < _steps.length - 1) {
        setState(() => _stepDone++);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      // Scheduled after the first frame so context.read is safe here.
      WidgetsBinding.instance.addPostFrameCallback((_) => _runAnalysis());
    }
  }

  Future<void> _runAnalysis() async {
    final plan = context.read<BusinessPlanProvider>();
    final apiClient = context.read<ApiClient>();
    await plan.generateAiReport(apiClient);
    if (!mounted) return;

    _timer?.cancel();
    setState(() => _stepDone = _steps.length);

    if (plan.reportError == null) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/feasibility-report');
      }
    }
    // On error we stay on this screen and show a retry option below.
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<BusinessPlanProvider>();
    final hasError = plan.reportError != null && !plan.isGeneratingReport;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // SingleChildScrollView + a min-height ConstrainedBox: keeps the
            // content vertically centered like before when it's short, but
            // lets it scroll instead of overflowing when the error message
            // (which can be a long raw exception) is long.
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.containerPadding),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasError
                            ? "We couldn't reach GramUdyam AI"
                            : 'GramUdyam is understanding your local market...',
                        style: AppText.headlineMd,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      if (!hasError)
                        ...List.generate(_steps.length, (i) {
                          final done = i < _stepDone;
                          final active = i == _stepDone;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Icon(
                                  done
                                      ? Icons.check_circle
                                      : active
                                          ? Icons.sync
                                          : Icons.pending,
                                  color: done ? AppColors.primary : AppColors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Text(_steps[i], style: AppText.bodyMd),
                              ],
                            ),
                          );
                        })
                      else
                        Text(
                          _friendlyErrorMessage(plan.reportError!),
                          style: AppText.bodyMd,
                          textAlign: TextAlign.center,
                        ),
                      const SizedBox(height: 32),
                      if (hasError)
                        GramPrimaryButton(
                          label: 'Try again',
                          leadingIcon: Icons.refresh,
                          onPressed: () {
                            setState(() => _stepDone = 1);
                            _runAnalysis();
                          },
                        )
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.record_voice_over, color: AppColors.tertiary),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text('"Wait a moment, I am looking at your village details."',
                                  style: AppText.bodyMd, textAlign: TextAlign.center),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// The raw exception from ApiException can be a long, technical multi-line
  /// string (e.g. a nested Gemini/HTTP error body) — not something a
  /// low-literacy user should be shown as-is. Collapse anything long/nested
  /// into one plain sentence; keep short messages (like a plain timeout) as
  /// they are.
  String _friendlyErrorMessage(String raw) {
    if (raw.length <= 120 && !raw.contains('{')) return raw;
    return "Something went wrong while generating your report. Please check your internet connection and try again.";
  }
}
