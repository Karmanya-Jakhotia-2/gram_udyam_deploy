/// The AI-generated feasibility report returned by our backend's
/// `/api/report/generate` endpoint (backend calls Gemini with the user's
/// own form inputs — village, business, savings, income, debt — and
/// returns this structured result).
class BusinessReport {
  final String demandLevel;
  final String demandSummary;
  final String competitionLevel;
  final String competitionSummary;
  final int profitPotentialStars;
  final String pricingStrategy;
  final String recommendedLoanScheme;
  final String nextStepRecommendation;
  final String riskMitigation;
  final List<String> swotStrengths;
  final List<String> swotRisks;

  const BusinessReport({
    required this.demandLevel,
    required this.demandSummary,
    required this.competitionLevel,
    required this.competitionSummary,
    required this.profitPotentialStars,
    required this.pricingStrategy,
    required this.recommendedLoanScheme,
    required this.nextStepRecommendation,
    required this.riskMitigation,
    required this.swotStrengths,
    required this.swotRisks,
  });

  factory BusinessReport.fromJson(Map<String, dynamic> json) => BusinessReport(
        demandLevel: json['demandLevel'] as String? ?? 'Moderate',
        demandSummary: json['demandSummary'] as String? ?? '',
        competitionLevel: json['competitionLevel'] as String? ?? 'Moderate',
        competitionSummary: json['competitionSummary'] as String? ?? '',
        profitPotentialStars: (json['profitPotentialStars'] as num?)?.toInt() ?? 3,
        pricingStrategy: json['pricingStrategy'] as String? ?? '',
        recommendedLoanScheme: json['recommendedLoanScheme'] as String? ?? '',
        nextStepRecommendation: json['nextStepRecommendation'] as String? ?? '',
        riskMitigation: json['riskMitigation'] as String? ?? '',
        swotStrengths: (json['swotStrengths'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        swotRisks: (json['swotRisks'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'demandLevel': demandLevel,
        'demandSummary': demandSummary,
        'competitionLevel': competitionLevel,
        'competitionSummary': competitionSummary,
        'profitPotentialStars': profitPotentialStars,
        'pricingStrategy': pricingStrategy,
        'recommendedLoanScheme': recommendedLoanScheme,
        'nextStepRecommendation': nextStepRecommendation,
        'riskMitigation': riskMitigation,
        'swotStrengths': swotStrengths,
        'swotRisks': swotRisks,
      };
}
