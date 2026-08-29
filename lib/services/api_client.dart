import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import '../models/business_report.dart';

/// Talks to OUR backend (see /backend in this package), never directly to
/// Sarvam/Bhashini. Keeps the provider's API key server-side and lets us
/// swap providers later without touching the app.
class ApiClient {
  ApiClient({required this.baseUrl});

  /// e.g. https://api.gramudyam.in  (set per-environment; see .env handling
  /// notes at the bottom of this file for build flavors)
  final String baseUrl;

  static const _timeout = Duration(seconds: 45);

  /// Translate [text] from [sourceLang] to [targetLang], e.g. "en-IN" -> "hi-IN".
  /// Pass sourceLang: 'auto' to let the backend detect it.
  Future<String> translate({
    required String text,
    required String sourceLang,
    required String targetLang,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/translate'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'input': text,
            'source_language_code': sourceLang,
            'target_language_code': targetLang,
          }),
        )
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw ApiException('Translate failed (${res.statusCode}): ${res.body}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['translated_text'] as String;
  }

  /// Sends a recorded audio clip (wav/m4a/opus) for speech-to-text.
  /// [langHint] like "hi-IN" improves accuracy; use "unknown" to auto-detect.
  Future<String> speechToText({
    required Uint8List audioBytes,
    required String filename,
    required String langHint,
  }) async {
    final uri = Uri.parse('$baseUrl/api/voice/stt');
    final request = http.MultipartRequest('POST', uri)
      ..fields['language_code'] = langHint
      ..files.add(http.MultipartFile.fromBytes('audio', audioBytes, filename: filename));

    final streamed = await request.send().timeout(_timeout);
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 200) {
      throw ApiException('STT failed (${res.statusCode}): ${res.body}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['transcript'] as String;
  }

  /// Text-to-speech: returns raw audio bytes (wav) the app can play.
  Future<Uint8List> textToSpeech({
    required String text,
    required String langCode,
    String? speaker,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/voice/tts'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'text': text,
            'target_language_code': langCode,
            if (speaker != null) 'speaker': speaker,
          }),
        )
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw ApiException('TTS failed (${res.statusCode}): ${res.body}');
    }
    return res.bodyBytes;
  }

  /// Sends one freeform transcript (e.g. "mera naam Ramesh hai, income
  /// pandrah hazaar hai...") to the backend's Gemini-powered extractor and
  /// gets back only the fields it could confidently find, keyed by
  /// [FieldSpec.key]. Missing/unclear fields are simply absent from the map.
  Future<Map<String, dynamic>> extractFields({
    required String transcript,
    required String langCode,
    required List<FieldSpec> fields,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/voice/extract'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'transcript': transcript,
            'language_code': langCode,
            'fields': fields.map((f) => f.toJson()).toList(),
          }),
        )
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw ApiException('Extract failed (${res.statusCode}): ${res.body}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return (body['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> extractPageOne({
    required String applicationId,
    required String transcript,
  }) => _extractIntake('/api/intake/page-one', applicationId, transcript);

  Future<Map<String, dynamic>> extractPageTwo({
    required String applicationId,
    required String transcript,
  }) => _extractIntake('/api/intake/page-two', applicationId, transcript);

  Future<Map<String, dynamic>> extractStructuredIntake({
    required String applicationId,
    required String transcript,
  }) => _extractIntake('/api/intake/extract', applicationId, transcript);

  /// Sends the entrepreneur's own entered business-plan fields (village,
  /// business idea, savings, monthly income, existing debt) to the backend,
  /// which asks Gemini to generate the actual feasibility report content
  /// (demand, competition, pricing, risks, recommended loan scheme, etc.)
  /// shown on the Feasibility Report screen and in the PDF.
  Future<BusinessReport> generateReport({
    required String village,
    required String business,
    required String savings,
    String monthlyIncome = '',
    String existingDebt = '',
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/report/generate'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'village': village,
            'business': business,
            'savings': savings,
            'monthlyIncome': monthlyIncome,
            'existingDebt': existingDebt,
          }),
        )
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw ApiException('Report generation failed (${res.statusCode}): ${res.body}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return BusinessReport.fromJson(body['report'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _extractIntake(
    String path,
    String applicationId,
    String transcript,
  ) async {
    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'applicationId': applicationId, 'sarvamTranscript': transcript}),
    ).timeout(_timeout);
    if (res.statusCode != 200) {
      throw ApiException('Intake extraction failed (${res.statusCode}): ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}

/// Describes one form field for [ApiClient.extractFields]/Gemini so it knows
/// what to listen for and what shape/type of value to return.
class FieldSpec {
  const FieldSpec({required this.key, required this.label, this.type});

  /// Key the value comes back under, e.g. "monthly_income" — should match
  /// the key you use to update your TextEditingController.
  final String key;

  /// Human description Gemini uses to find the value, e.g.
  /// "Monthly household/business income in rupees".
  final String label;

  /// Optional hint like "number", "10-digit phone", "free text".
  final String? type;

  Map<String, String> toJson() => {
        'key': key,
        'label': label,
        if (type != null) 'type': type!,
      };
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// --- Build-time base URL ---
/// Run with:
///   flutter run --dart-define=API_BASE_URL=https://api.gramudyam.in
/// Falls back to a local dev server for `flutter run` with no flags.
const String kDefaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  // Dev machine's LAN IP (Wi-Fi adapter) — works for a physical phone on the
  // same Wi-Fi network as this computer. Update this if the IP changes
  // (e.g. reconnecting to Wi-Fi can assign a new one), or override per-run
  // with --dart-define=API_BASE_URL=http://<ip>:4000.
  // For the Android emulator instead, use http://10.0.2.2:4000.
  defaultValue: 'http://192.168.19.186:4000',
);
