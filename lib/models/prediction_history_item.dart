class PredictionHistoryItem {
  const PredictionHistoryItem({
    required this.id,
    required this.predictedDefect,
    required this.probabilityOfDefect,
    required this.model,
    required this.createdAt,
  });

  final int id;
  final bool predictedDefect;
  final double probabilityOfDefect;
  final String model;
  final DateTime createdAt;

  factory PredictionHistoryItem.fromJson(Map<String, dynamic> json) {
    return PredictionHistoryItem(
      id: (json['id'] as num).toInt(),
      predictedDefect: json['predicted_defect'] == true,
      probabilityOfDefect: (json['probability_of_defect'] as num).toDouble(),
      model: json['model'] as String? ?? 'Unknown model',
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
