import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/surface_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: const [
        Text(
          'How the system works',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 8),
        Text(
          'Developers enter software metrics. Flutter sends the request to Spring Boot. Spring Boot calls the Python FastAPI service, which loads the trained model and returns a prediction.',
          style: TextStyle(color: AppColors.muted, height: 1.5),
        ),
        SizedBox(height: 16),
        _InfoCard(
          title: 'Decision Tree',
          body:
              'A flowchart of questions about complexity, size, and branches. Easy to explain, but a single tree can overfit.',
        ),
        SizedBox(height: 12),
        _InfoCard(
          title: 'Random Forest',
          body:
              'Many decision trees vote together. Combining trees usually improves stability and reduces overfitting.',
        ),
        SizedBox(height: 12),
        _InfoCard(
          title: 'Logistic Regression',
          body:
              'Estimates the probability that a module is defective, then uses a 50% threshold. The deployed API currently serves this trained model.',
        ),
        SizedBox(height: 16),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Why compare models?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text(
                'Accuracy, precision, recall, and F1-score are used to choose the best classifier for NASA PROMISE CM1. Recall is especially important because the goal is to catch as many defective modules as possible.',
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(color: AppColors.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
