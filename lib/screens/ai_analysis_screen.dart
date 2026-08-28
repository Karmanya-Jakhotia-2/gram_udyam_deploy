import 'dart:async';
import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 700), (t) {
      setState(() => _stepDone++);
      if (_stepDone >= _steps.length) {
        t.cancel();
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/feasibility-report');
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.containerPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('GramUdyam is understanding your local market...',
                    style: AppText.headlineMd, textAlign: TextAlign.center),
                const SizedBox(height: 32),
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
                }),
                const SizedBox(height: 32),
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
      ),
    );
  }
}
