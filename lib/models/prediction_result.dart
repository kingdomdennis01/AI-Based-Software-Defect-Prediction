class PredictionResult {
  const PredictionResult({
    required this.predictedDefect,
    required this.probabilityOfDefect,
    required this.model,
  });

  final bool predictedDefect;
  final double probabilityOfDefect;
  final String model;

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      predictedDefect: json['predicted_defect'] == true,
      probabilityOfDefect: (json['probability_of_defect'] as num).toDouble(),
      model: json['model'] as String? ?? 'Unknown model',
    );
  }

  String get label => predictedDefect ? 'Defective' : 'Non-defective';

  int get probabilityPercent => (probabilityOfDefect * 100).round();
}
