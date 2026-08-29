import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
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
///     speech), fall back to recording a short clip with the `record`
///     package and sending it to the backend's /api/voice/stt, which proxies
///     to Sarvam's Saaras (STT) model. This path is fully wired below — the
///     caller doesn't need to know which path was used; [onResult] fires
///     with the transcript either way, and stopListening() ends whichever
///     path is active.
class VoiceService extends ChangeNotifier {
  VoiceService({required this.apiClient});

  final ApiClient apiClient;
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();

  VoiceState _state = VoiceState.idle;
  VoiceState get state => _state;

  String _lastRecognized = '';
  String get lastRecognized => _lastRecognized;

  String? _lastError;
  String? get lastError => _lastError;

  bool _speechAvailable = false;

  // Set while a cloud recording is in progress, so stopListening() knows
  // which path to tear down and where to deliver the transcript.
  bool _cloudRecording = false;
  String? _cloudRecordingPath;
  String? _cloudSpeechCode;
  void Function(String text)? _cloudOnResult;

  Future<bool> init() async {
    _speechAvailable = await _speech.initialize(
      onError: (e) => debugPrint('speech_to_text error: $e'),
      onStatus: (s) => debugPrint('speech_to_text status: $s'),
    );
    return true; // Cloud recording path means voice input can still work even if false.
  }

  void _setState(VoiceState s) {
    _state = s;
    notifyListeners();
  }

  /// Start listening. [speechCode] is a BCP-47 tag like "hi-IN" / "mr-IN" /
  /// "en-IN" (see AppLanguage.speechCode). Calls [onResult] with the final
  /// transcript once recognition completes.
  ///
  /// On-device recognition finishes itself (Flutter's speech_to_text engine
  /// detects the end of the sentence). The cloud fallback path instead
  /// records until the caller calls [stopListening] — the same "tap again
  /// to stop" gesture already used everywhere in the app.
  Future<void> startListening({
    required String speechCode,
    required void Function(String text) onResult,
  }) async {
    _lastError = null;

    final requestedLanguage = speechCode.split('-').first.toLowerCase();
    final deviceLocaleSupported = _speechAvailable &&
        (await _speech.locales()).any(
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
    await _startCloudRecording(speechCode: speechCode, onResult: onResult);
  }

  Future<void> _startCloudRecording({
    required String speechCode,
    required void Function(String text) onResult,
  }) async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        _lastError = 'Microphone permission is required for voice input.';
        _setState(VoiceState.error);
        return;
      }

      final path = '${Directory.systemTemp.path}/gramudyam_stt_${DateTime.now().millisecondsSinceEpoch}.wav';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      _cloudRecording = true;
      _cloudRecordingPath = path;
      _cloudSpeechCode = speechCode;
      _cloudOnResult = onResult;
      _setState(VoiceState.listening);
    } catch (e) {
      _lastError = 'Could not start voice recording: $e';
      _cloudRecording = false;
      _setState(VoiceState.error);
    }
  }

  Future<void> stopListening() async {
    if (_cloudRecording) {
      await _finishCloudRecording();
      return;
    }
    if (_speech.isListening) {
      await _speech.stop();
    }
    _setState(VoiceState.idle);
  }

  Future<void> _finishCloudRecording() async {
    final onResult = _cloudOnResult;
    final speechCode = _cloudSpeechCode ?? 'en-IN';
    _cloudRecording = false;

    try {
      final path = await _recorder.stop() ?? _cloudRecordingPath;
      if (path == null) {
        throw Exception('No recording captured');
      }
      final file = File(path);
      final bytes = await file.readAsBytes();
      // Best-effort cleanup; not critical if it fails.
      unawaited(file.delete().catchError((_) => file));

      if (bytes.isEmpty) {
        _setState(VoiceState.idle);
        return;
      }

      _setState(VoiceState.processingCloud);
      final transcript = await apiClient.speechToText(
        audioBytes: bytes,
        filename: 'clip.wav',
        langHint: speechCode,
      );
      _lastRecognized = transcript;
      _setState(VoiceState.idle);
      onResult?.call(transcript);
    } catch (e) {
      _lastError = e.toString();
      _setState(VoiceState.error);
    } finally {
      _cloudRecordingPath = null;
      _cloudSpeechCode = null;
      _cloudOnResult = null;
    }
  }

  /// Cloud fallback path: pass raw recorded audio bytes (wav/m4a) here
  /// directly, if you already have a clip (e.g. from a custom recording UI).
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
    _recorder.dispose();
    super.dispose();
  }
}
