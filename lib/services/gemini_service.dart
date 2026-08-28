import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/business_intake.dart';
class GeminiService {
  static const baseUrl=String.fromEnvironment('API_BASE_URL',defaultValue:'http://10.0.2.2:8000');
  Future<FeasibilityReport> analyze(String transcript) async { final r=await http.post(Uri.parse('$baseUrl/analyze-business'),headers:{'Content-Type':'application/json'},body:jsonEncode({'transcript':transcript})).timeout(const Duration(seconds:60)); if(r.statusCode<200||r.statusCode>=300) throw Exception('AI service error ${r.statusCode}: ${r.body}'); final j=jsonDecode(r.body) as Map<String,dynamic>; final i=BusinessIntake.fromJson(Map<String,dynamic>.from(j['intake']??{}),rawTranscript:transcript); return FeasibilityReport.fromJson(Map<String,dynamic>.from(j['report']??{}),i); }
}
