import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/surface_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onPredict});

  final VoidCallback? onPredict;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final dateFormat = DateFormat('d MMM yyyy, HH:mm');

    return RefreshIndicator(
      onRefresh: session.refreshHistory,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Welcome back',
            style: TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            session.email ?? 'Developer',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use this dashboard to prioritize testing. Recall matters here: missing a defective module is costlier than reviewing a clean one.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatChip(
                label: 'Predictions',
                value: '${session.totalPredictions}',
              ),
              _StatChip(
                label: 'Likely defective',
                value: '${session.defectiveCount}',
                color: AppColors.danger,
              ),
              _StatChip(
                label: 'Likely clean',
                value: '${session.cleanCount}',
                color: AppColors.success,
              ),
              _StatChip(
                label: 'Avg. defect probability',
                value: session.totalPredictions == 0
                    ? '—'
                    : '${(session.averageProbability * 100).round()}%',
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            child: session.totalPredictions == 0
                ? Column(
                    children: [
                      const Icon(
                        Icons.insights_outlined,
                        size: 42,
                        color: AppColors.accent,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No predictions yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Run a prediction with software metrics to see risk trends and recent results.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted, height: 1.5),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: onPredict,
                        child: const Text('Predict a module'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Outcome mix',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 180,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 4,
                            centerSpaceRadius: 48,
                            sections: [
                              PieChartSectionData(
                                value: session.defectiveCount.toDouble(),
                                color: AppColors.danger,
                                title: session.defectiveCount == 0
                                    ? ''
                                    : '${session.defectiveCount}',
                                radius: 46,
                              ),
                              PieChartSectionData(
                                value: session.cleanCount.toDouble(),
                                color: AppColors.success,
                                title: session.cleanCount == 0
                                    ? ''
                                    : '${session.cleanCount}',
                                radius: 46,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Row(
                        children: [
                          _Legend(color: AppColors.danger, label: 'Defective'),
                          SizedBox(width: 16),
                          _Legend(color: AppColors.success, label: 'Non-defective'),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Recent predictions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (session.history.isEmpty)
            const SurfaceCard(
              child: Text(
                'History is empty. After you run predictions, they are stored for this account.',
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
            )
          else
            ...session.history.take(12).map((item) {
              final color =
                  item.predictedDefect ? AppColors.danger : AppColors.success;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.predictedDefect
                                  ? 'Defective'
                                  : 'Non-defective',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${item.model} · ${dateFormat.format(item.createdAt)}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(item.probabilityOfDefect * 100).round()}%',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    this.color = AppColors.accent,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150),
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}
