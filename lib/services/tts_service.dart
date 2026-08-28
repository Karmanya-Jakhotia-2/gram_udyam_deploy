import 'package:flutter_tts/flutter_tts.dart';
class TtsService { final FlutterTts _tts=FlutterTts(); Future<void> speak(String text) async { await _tts.setSpeechRate(0.46); await _tts.setPitch(1); await _tts.stop(); await _tts.speak(text); } Future<void> stop()=>_tts.stop(); }
