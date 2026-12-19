import 'sentiment_model.dart';
import 'ward_model.dart';

class ClientModel {
  final String id;
  final String name;
  final String constituency;
  final String region;
  final int totalVoters;
  final int totalBooths;
  final int voterOutreachPercent;
  final int grievancesResolved;
  final int grievancesPending;
  final SentimentModel sentiment;
  final List<WardModel> wards;

  const ClientModel({
    required this.id,
    required this.name,
    required this.constituency,
    required this.region,
    required this.totalVoters,
    required this.totalBooths,
    required this.voterOutreachPercent,
    required this.grievancesResolved,
    required this.grievancesPending,
    required this.sentiment,
    required this.wards,
  });

  int get totalGrievances => grievancesResolved + grievancesPending;

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'] as String,
      name: json['name'] as String,
      constituency: json['constituency'] as String,
      region: json['region'] as String,
      totalVoters: json['totalVoters'] as int,
      totalBooths: json['totalBooths'] as int,
      voterOutreachPercent: json['voterOutreachPercent'] as int,
      grievancesResolved: json['grievancesResolved'] as int,
      grievancesPending: json['grievancesPending'] as int,
      sentiment:
      SentimentModel.fromJson(json['sentiment'] as Map<String, dynamic>),
      wards: (json['wards'] as List)
          .map((w) => WardModel.fromJson(w as Map<String, dynamic>))
          .toList(),
    );
  }
}