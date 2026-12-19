class SentimentModel {
  final int positive;
  final int neutral;
  final int negative;

  const SentimentModel({
    required this.positive,
    required this.neutral,
    required this.negative,
  });

  factory SentimentModel.fromJson(Map<String, dynamic> json) {
    return SentimentModel(
      positive: json['positive'] as int,
      neutral: json['neutral'] as int,
      negative: json['negative'] as int,
    );
  }
}