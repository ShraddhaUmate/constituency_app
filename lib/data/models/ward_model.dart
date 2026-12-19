class WardModel {
  final String id;
  final String name;
  final int voters;
  final int booths;
  final int outreachPercent;
  final int resolved;
  final int pending;
  final String sentiment; // Positive / Neutral / Negative

  const WardModel({
    required this.id,
    required this.name,
    required this.voters,
    required this.booths,
    required this.outreachPercent,
    required this.resolved,
    required this.pending,
    required this.sentiment,
  });

  factory WardModel.fromJson(Map<String, dynamic> json) {
    return WardModel(
      id: json['id'] as String,
      name: json['name'] as String,
      voters: json['voters'] as int,
      booths: json['booths'] as int,
      outreachPercent: json['outreachPercent'] as int,
      resolved: json['resolved'] as int,
      pending: json['pending'] as int,
      sentiment: json['sentiment'] as String,
    );
  }
}