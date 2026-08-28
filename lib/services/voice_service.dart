import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'api_client.dart';

enum VoiceState { idle, listening, processingCloud, speaking, error }

/// Wraps voice input/output for the app.
///
/// Strategy (matches the "offline-first, cloud-enhanced" architecture in the
/// Executive Summary):
///  1. Try the PHONE'S OWN speech recognizer/TTS first (speech_to_text /
///     flutter_tts). Free, works with patchy connectivity, decent for
///     Hindi/Marathi on most modern Android phones because it delegates to
///     Google's on-device/voice-typing engine.
///  2. If the on-device engine isn't available for the selected language
///     (common on older/budget phones, or for STT accuracy on rural/ accented
///     speech), fall back to the backend's /api/voice/stt and /api/voice/tts,
///     which proxy to Sarvam's Saaras (STT) and Bulbul (TTS) Indic models.
class VoiceService extends ChangeNotifier {
  VoiceService({required this.apiClient});

  final ApiClient apiClient;
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();

  VoiceState _state = VoiceState.idle;
  VoiceState get state => _state;

  String _lastRecognized = '';
  String get lastRecognized => _lastRecognized;

  String? _lastError;
  String? get lastError => _lastError;

  bool _speechAvailable = false;

  Future<bool> init() async {
    _speechAvailable = await _speech.initialize(
      onError: (e) => debugPrint('speech_to_text error: $e'),
      onStatus: (s) => debugPrint('speech_to_text status: $s'),
    );
    return _speechAvailable;
  }

  void _setState(VoiceState s) {
    _state = s;
    notifyListeners();
  }

  /// Start listening. [speechCode] is a BCP-47 tag like "hi-IN" / "mr-IN" /
  /// "en-IN" (see AppLanguage.speechCode). Calls [onResult] with the final
  /// transcript once recognition completes.
  Future<void> startListening({
    required String speechCode,
    required void Function(String text) onResult,
  }) async {
    _lastError = null;

    final requestedLanguage = speechCode.split('-').first.toLowerCase();
    final deviceLocaleSupported = _speechAvailable && (await _speech.locales()).any(
        (l) => l.localeId.replaceAll('_', '-').toLowerCase().split('-').first == requestedLanguage,
      );

    if (_speechAvailable && deviceLocaleSupported) {
      _setState(VoiceState.listening);
      final locale = (await _speech.locales()).firstWhere(
        (l) => l.localeId.replaceAll('_', '-').toLowerCase().split('-').first == requestedLanguage,
      );
      await _speech.listen(
        localeId: locale.localeId,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        onResult: (result) {
          _lastRecognized = result.recognizedWords;
          if (result.finalResult) {
            _setState(VoiceState.idle);
            onResult(_lastRecognized);
          }
        },
      );
      return;
    }

    // On-device recognizer unavailable/unsupported for this language ->
    // record a short clip and send it to our backend (Sarvam Saaras STT).
    // NOTE: recording implementation (e.g. the `record` package) is left to
    // be wired into the app's mic button; this call assumes you already
    // have raw audio bytes captured (see VoiceInputButton for the flow).
    _setState(VoiceState.error);
    _lastError = 'On-device recognition unavailable for $speechCode; use cloud STT path.';
    notifyListeners();
  }

  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
    _setState(VoiceState.idle);
  }

  /// Cloud fallback path: pass raw recorded audio bytes (wav/m4a) here.
  Future<String> transcribeViaCloud({
    required Uint8List audioBytes,
    required String filename,
    required String speechCode,
  }) async {
    _setState(VoiceState.processingCloud);
    try {
      final text = await apiClient.speechToText(
        audioBytes: audioBytes,
        filename: filename,
        langHint: speechCode,
      );
      _lastRecognized = text;
      _setState(VoiceState.idle);
      return text;
    } catch (e) {
      _lastError = e.toString();
      _setState(VoiceState.error);
      rethrow;
    }
  }

  /// Speak [text] aloud. Tries on-device TTS first; falls back to the
  /// backend's Bulbul-powered TTS if the device has no voice pack installed
  /// for [speechCode] (common for Marathi on budget devices).
  Future<void> speak(String text, {required String speechCode}) async {
    _setState(VoiceState.speaking);
    try {
      await _tts.setLanguage(speechCode);
      final languageAvailable = await _tts.isLanguageAvailable(speechCode) ?? false;

      if (languageAvailable) {
        await _tts.setSpeechRate(0.45); // slower, clearer for first-time users
        await _tts.speak(text);
      } else {
        final audioBytes = await apiClient.textToSpeech(text: text, langCode: speechCode);
        await _player.play(BytesSource(audioBytes));
      }
    } catch (e) {
      _lastError = e.toString();
      _setState(VoiceState.error);
      return;
    }
    _setState(VoiceState.idle);
  }

  /// Always use the backend Sarvam TTS path for important explanations.
  Future<void> speakWithSarvam(String text, {required String speechCode}) async {
    _setState(VoiceState.speaking);
    try {
      final audioBytes = await apiClient.textToSpeech(text: text, langCode: speechCode);
      await _player.play(BytesSource(audioBytes));
      _setState(VoiceState.idle);
    } catch (e) {
      _lastError = e.toString();
      _setState(VoiceState.error);
    }
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    await _player.stop();
    _setState(VoiceState.idle);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
