import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/business_report.dart';
import '../services/api_client.dart';

class BusinessRecord {
  final String id;
  final String village;
  final String savings;
  final String business;
  final String monthlyIncome;
  final String phoneNumber;
  final String aadharLastFour;
  final String existingDebt;

  const BusinessRecord({
    required this.id,
    required this.village,
    required this.savings,
    required this.business,
    this.monthlyIncome = '',
    this.phoneNumber = '',
    this.aadharLastFour = '',
    this.existingDebt = '',
  });

  factory BusinessRecord.fromJson(Map<String, dynamic> json) => BusinessRecord(
        id: json['id'] as String,
        village: json['village'] as String? ?? '',
        savings: json['savings'] as String? ?? '',
        business: json['business'] as String? ?? '',
        monthlyIncome: json['monthlyIncome'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        aadharLastFour: json['aadharLastFour'] as String? ?? '',
        existingDebt: json['existingDebt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'village': village,
        'savings': savings,
        'business': business,
        'monthlyIncome': monthlyIncome,
        'phoneNumber': phoneNumber,
        'aadharLastFour': aadharLastFour,
        'existingDebt': existingDebt,
      };
}

class BusinessPlanProvider extends ChangeNotifier {
  static const _businessesKey = 'gramudyam_businesses';
  final String applicationId = DateTime.now().millisecondsSinceEpoch.toString();
  String village = '';
  String savings = '';
  String business = '';
  String monthlyIncome = '';
  String aadhaarNumber = '';
  String phoneNumber = '';
  String existingDebt = '';
  String aadharLastFour = '';
  final Map<String, String> uploadedDocuments = {};
  List<BusinessRecord> _businesses = [];
  String? _selectedBusinessId;

  BusinessReport? aiReport;
  bool isGeneratingReport = false;
  String? reportError;

  /// Calls the backend, which sends this business's actual entered inputs
  /// (village, business, savings, income, debt) to Gemini and returns the
  /// generated feasibility report. Populates [aiReport] on success, or
  /// [reportError] on failure, and notifies listeners either way.
  Future<void> generateAiReport(ApiClient client) async {
    isGeneratingReport = true;
    reportError = null;
    notifyListeners();
    try {
      aiReport = await client.generateReport(
        village: village.trim(),
        business: business.trim(),
        savings: savings.trim(),
        monthlyIncome: monthlyIncome.trim(),
        existingDebt: existingDebt.trim(),
      );
    } catch (e) {
      reportError = e.toString();
    } finally {
      isGeneratingReport = false;
      notifyListeners();
    }
  }

  List<BusinessRecord> get businesses => List.unmodifiable(_businesses);
  String? get selectedBusinessId => _selectedBusinessId;

  Future<void> loadBusinesses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_businessesKey) ?? [];
    _businesses = raw
        .map((item) => BusinessRecord.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _persistBusinesses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_businessesKey, _businesses.map((item) => jsonEncode(item.toJson())).toList());
  }

  void updateBusiness({String? village, String? savings, String? business}) {
    if (village != null) this.village = village;
    if (savings != null) this.savings = savings;
    if (business != null) this.business = business;
    notifyListeners();
  }

  Future<void> saveCurrentBusiness() async {
    if (!hasRequiredBusinessDetails) return;
    final id = _selectedBusinessId ?? DateTime.now().microsecondsSinceEpoch.toString();
    final record = BusinessRecord(id: id, village: village.trim(), savings: savings.trim(), business: business.trim(), monthlyIncome: monthlyIncome.trim(), phoneNumber: phoneNumber.trim(), aadharLastFour: aadharLastFour.trim(), existingDebt: existingDebt.trim());
    final index = _businesses.indexWhere((item) => item.id == id);
    if (index == -1) {
      _businesses = [..._businesses, record];
    } else {
      _businesses[index] = record;
    }
    _selectedBusinessId = id;
    await _persistBusinesses();
    notifyListeners();
  }

  void selectBusiness(BusinessRecord record) {
    _selectedBusinessId = record.id;
    village = record.village;
    savings = record.savings;
    business = record.business;
    monthlyIncome = record.monthlyIncome;
    phoneNumber = record.phoneNumber;
    aadharLastFour = record.aadharLastFour;
    existingDebt = record.existingDebt;
    aadhaarNumber = record.aadharLastFour;
    uploadedDocuments.clear();
    aiReport = null;
    reportError = null;
    notifyListeners();
  }

  void startAnotherBusiness() {
    _selectedBusinessId = null;
    village = '';
    savings = '';
    business = '';
    monthlyIncome = '';
    aadhaarNumber = '';
    phoneNumber = '';
    existingDebt = '';
    aadharLastFour = '';
    uploadedDocuments.clear();
    aiReport = null;
    reportError = null;
    notifyListeners();
  }

  void updatePersonal({String? monthlyIncome, String? aadhaarNumber, String? phoneNumber, String? existingDebt}) {
    if (monthlyIncome != null) this.monthlyIncome = monthlyIncome;
    if (aadhaarNumber != null) this.aadhaarNumber = aadhaarNumber;
    if (phoneNumber != null) this.phoneNumber = phoneNumber;
    if (existingDebt != null) this.existingDebt = existingDebt;
    notifyListeners();
  }

  void setAadharLastFour(String value) {
    aadharLastFour = value;
    notifyListeners();
  }

  String get businessName => business.trim().isEmpty ? 'Business plan' : business.trim();
  String get location => village.trim().isEmpty ? 'Village not provided' : village.trim();
  bool get hasRequiredBusinessDetails => village.trim().isNotEmpty && savings.trim().isNotEmpty && business.trim().isNotEmpty;
  bool get hasRequiredPersonalDetails => monthlyIncome.trim().isNotEmpty && RegExp(r'^\d{4}$').hasMatch(aadharLastFour.trim()) && RegExp(r'^\d{10}$').hasMatch(phoneNumber.trim());

  void setDocument(String document, String filename) {
    uploadedDocuments[document] = filename;
    notifyListeners();
  }

  bool hasDocument(String document) => uploadedDocuments.containsKey(document);
  String get demandAssessment => business.toLowerCase().contains('dairy') || business.toLowerCase().contains('grocery') || business.toLowerCase().contains('shop') ? 'Strong local demand' : 'Promising demand; validate with nearby customers';
  String get competitionAssessment => business.toLowerCase().contains('grocery') ? 'Moderate competition' : 'Low to moderate competition';
  String get pricingRecommendation => savings.trim().isEmpty ? 'Compare local prices before setting rates' : 'Use local market rates and protect your savings buffer';
  String get nextStepRecommendation {
    final amount = double.tryParse(savings);
    return amount != null && amount >= 50000 ? 'Start with a small pilot using your savings and track weekly sales.' : 'Build a small emergency buffer and explore a suitable micro-loan for launch.';
  }
  String get riskMitigation => existingDebt.trim().isNotEmpty && existingDebt != '0' ? 'Existing debt detected: keep the new repayment affordable and avoid over-borrowing.' : 'Start with essential equipment only and review costs after the first month.';
}
