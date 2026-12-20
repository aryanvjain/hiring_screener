import '../../core/models/score_item.dart';
import 'package:flutter/material.dart';

import '../../core/models/application.dart';
import '../../core/theme.dart';

class MyResultsScreen extends StatelessWidget {
  const MyResultsScreen({super.key});

  // Temporary demo data. We'll connect actual applications later.
  static const List<Application> _demoResults = [
    Application(
      id: 'job003_candidate001',
      jobId: 'job003',
      candidateId: 'candidate001',
      companyId: 'company003',
      jobTitle: 'Applied AI Engineer',
      candidateName: 'Joel',
      status: ApplicationStatus.graded,
      score: 86,
      feedback:
          'Your implementation demonstrates good code organisation, '
          'effective data processing and a clear understanding of '
          'machine learning concepts. Some improvements can be made '
          'to edge-case handling and documentation.',
      breakdown: [
        ScoreItem(
          criterion: 'Code quality',
          points: 23,
          maxPoints: 25,
          reason: 'Clean structure and readable implementation.',
        ),
        ScoreItem(
          criterion: 'Functionality',
          points: 22,
          maxPoints: 25,
          reason: 'Core functionality works as expected.',
        ),
        ScoreItem(
          criterion: 'Documentation',
          points: 21,
          maxPoints: 25,
          reason: 'Good explanation with some missing details.',
        ),
        ScoreItem(
          criterion: 'Design decisions',
          points: 20,
          maxPoints: 25,
          reason: 'Reasonable technical choices and approach.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Results'),
      ),
      body: _demoResults.isEmpty
          ? _buildEmptyState(context)
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screen),
              itemCount: _demoResults.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.m),
              itemBuilder: (context, index) {
                return _ResultCard(
                  application: _demoResults[index],
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.assessment_outlined,
              size: 56,
              color: AppColors.grey,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'No results yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.s),
            const Text(
              'Your graded projects and AI feedback will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final Application application;

  const _ResultCard({required this.application});

  @override
Widget build(BuildContext context) {
  final score = application.score ?? 0;

  return Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                application.jobTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.emerald.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'GRADED',
                style: TextStyle(
                  color: AppColors.emerald,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        Text(
          application.companyId,
          style: Theme.of(context).textTheme.bodySmall,
        ),
          const SizedBox(height: AppSpacing.s),
          Text(
            'Overall AI Score',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                score == score.roundToDouble()
                  ? score.toStringAsFixed(0)
                  : score.toStringAsFixed(1),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text('/100'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          const Divider(),

          if (application.breakdown.isNotEmpty) ...[
            Text(
              'Score Breakdown',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.m),

            ...application.breakdown.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.criterion,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${item.points == item.points.roundToDouble() ? item.points.toStringAsFixed(0) : item.points.toStringAsFixed(1)} / ${item.maxPoints == item.maxPoints.roundToDouble() ? item.maxPoints.toStringAsFixed(0) : item.maxPoints.toStringAsFixed(1)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s),
                    LinearProgressIndicator(
                      value: item.maxPoints > 0
                          ? (item.points / item.maxPoints).clamp(0.0, 1.0)
                          : 0,
                      backgroundColor: AppColors.border,
                      color: AppColors.emerald,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      item.reason,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey,
                          ),
                    ),
                  ],
                ),
              );
            }),
            const Divider(),
          ],

          Text(
            'AI Feedback',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            application.feedback ?? 'No feedback available yet.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );
}
}
