import 'package:flutter/material.dart';

import '../models/prediction_result.dart';
import '../theme/app_theme.dart';
import '../widgets/surface_card.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final PredictionResult result;

  @override
  Widget build(BuildContext context) {
    final defective = result.predictedDefect;
    final color = defective ? AppColors.danger : AppColors.success;

    return Scaffold(
      appBar: AppBar(title: const Text('Prediction result')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              SurfaceCard(
                color: color.withValues(alpha: 0.12),
                child: Column(
                  children: [
                    Icon(
                      defective
                          ? Icons.warning_amber_rounded
                          : Icons.verified_outlined,
                      color: color,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      result.label,
                      style: TextStyle(
                        color: color,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      defective
                          ? 'This module is likely to contain defects. Prioritize testing and review here.'
                          : 'This module is predicted as non-defective. Keep it in the normal testing queue.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confidence',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: result.probabilityOfDefect,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(99),
                      color: color,
                      backgroundColor: AppColors.surfaceHigh,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${result.probabilityPercent}% probability of defect',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Model: ${result.model}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The live service currently serves the trained Logistic Regression model. A module is classified as defective when the predicted probability is at least 50%.',
                      style: TextStyle(
                        color: AppColors.muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Run another prediction'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
