class BusinessIntake {
  final String rawTranscript, name, businessType, location;
  final double monthlyIncome, savings, estimatedInvestment, existingDebt;
  final bool loanRequired;
  final Map<String, dynamic> extra;
  const BusinessIntake({required this.rawTranscript,this.name='',this.businessType='',this.location='',this.monthlyIncome=0,this.savings=0,this.estimatedInvestment=0,this.existingDebt=0,this.loanRequired=false,this.extra=const {}});
  factory BusinessIntake.fromJson(Map<String,dynamic> j,{String rawTranscript=''}){
    double n(dynamic v)=>v is num?v.toDouble():double.tryParse('${v??''}'.replaceAll(RegExp(r'[^0-9.]'),''))??0;
    return BusinessIntake(rawTranscript:rawTranscript,name:'${j['name']??''}',businessType:'${j['business_type']??''}',location:'${j['location']??''}',monthlyIncome:n(j['monthly_income']),savings:n(j['savings']),estimatedInvestment:n(j['estimated_investment']),existingDebt:n(j['existing_debt']),loanRequired:j['loan_required']==true,extra:Map<String,dynamic>.from(j['extra'] is Map?j['extra']:{}));
  }
}
class FeasibilityReport {
  final String businessName, feasibility, demand, competition, pricingStrategy, summary;
  final int profitPotential; final double estimatedInvestment, recommendedLoan;
  final List<String> risks, recommendations; final BusinessIntake intake;
  const FeasibilityReport({required this.businessName,required this.feasibility,required this.demand,required this.competition,required this.profitPotential,required this.pricingStrategy,required this.summary,required this.estimatedInvestment,required this.recommendedLoan,required this.risks,required this.recommendations,required this.intake});
  factory FeasibilityReport.fromJson(Map<String,dynamic> j,BusinessIntake i){
    int stars(dynamic v)=>((v is num?v.toInt():int.tryParse('$v')??0).clamp(0,5));
    double n(dynamic v)=>v is num?v.toDouble():double.tryParse('$v'.replaceAll(RegExp(r'[^0-9.]'),''))??0;
    List<String> s(dynamic v)=>v is List?v.map((e)=>'$e').toList():<String>[];
    return FeasibilityReport(businessName:'${j['business_name']??i.businessType}',feasibility:'${j['feasibility']??'Needs more information'}',demand:'${j['demand']??'Unknown'}',competition:'${j['competition']??'Unknown'}',profitPotential:stars(j['profit_potential']),pricingStrategy:'${j['pricing_strategy']??'Use local market research before final pricing.'}',summary:'${j['summary']??''}',estimatedInvestment:n(j['estimated_investment']),recommendedLoan:n(j['recommended_loan']),risks:s(j['risks']),recommendations:s(j['recommendations']),intake:i);
  }
  String get speechText=>['Your GramUdyam business report for $businessName.','Overall feasibility: $feasibility.','Expected demand: $demand. Competition: $competition.','Profit potential: $profitPotential out of 5.','Pricing strategy: $pricingStrategy.',if(summary.isNotEmpty)'Summary: $summary.',if(recommendations.isNotEmpty)'Recommendations: ${recommendations.join('. ')}.',if(risks.isNotEmpty)'Important risks: ${risks.join('. ')}.'].join(' ');
}
