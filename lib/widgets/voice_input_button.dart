import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../services/voice_service.dart';

/// Drop-in replacement for the placeholder mic button described in the
/// README ("Voice/mic buttons show a snackbar placeholder"). Wire this into
/// any text field (business name, personal details, etc.) so users can speak
/// instead of typing.
///
/// Usage:
/// ```dart
/// VoiceInputButton(
///   onResult: (text) => setState(() => _controller.text = text),
/// )
/// ```
class VoiceInputButton extends StatelessWidget {
  const VoiceInputButton({super.key, required this.onResult});

  final void Function(String text) onResult;

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceService>();
    final lang = context.watch<LocaleProvider>().language;
    final listening = voice.state == VoiceState.listening;
    final processing = voice.state == VoiceState.processingCloud;

    return IconButton(
      tooltip: listening ? 'Stop' : 'Speak',
      icon: processing
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(listening ? Icons.mic : Icons.mic_none, color: listening ? Colors.red : null),
      onPressed: () async {
        if (listening) {
          await context.read<VoiceService>().stopListening();
          return;
        }
        final ok = await context.read<VoiceService>().init();
        if (!ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Voice input is not available on this device')),
          );
          return;
        }
        await context.read<VoiceService>().startListening(
              speechCode: lang.speechCode,
              onResult: onResult,
            );
      },
    );
  }
}

/// "Read this aloud" button for screens with dense text (feasibility report,
/// EMI plan) so low-literacy users can listen instead of reading.
class ReadAloudButton extends StatelessWidget {
  const ReadAloudButton({super.key, required this.textToRead});

  final String textToRead;

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceService>();
    final lang = context.watch<LocaleProvider>().language;
    final speaking = voice.state == VoiceState.speaking;

    return IconButton(
      tooltip: 'Read aloud',
      icon: Icon(speaking ? Icons.volume_up : Icons.volume_up_outlined),
      onPressed: () {
        if (speaking) {
          context.read<VoiceService>().stopSpeaking();
        } else {
          context.read<VoiceService>().speak(textToRead, speechCode: lang.speechCode);
        }
      },
    );
  }
}
