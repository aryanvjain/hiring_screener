import 'package:flutter/material.dart';
import 'my_project_screen.dart';
import '../../core/models/application.dart';
import '../../core/theme.dart';

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  static final List<Application> _demoApplications = [
    Application(
      id: 'job002_candidate001',
      jobId: 'job002',
      candidateId: 'candidate001',
      companyId: 'company002',
      jobTitle: 'Backend Node.js Developer',
      candidateName: 'Joel',
      status: ApplicationStatus.applied,
      appliedAt: DateTime.now(),
      dueAt: DateTime.now().add(const Duration(days: 3)),
    ),
    Application(
      id: 'job003_candidate001',
      jobId: 'job003',
      candidateId: 'candidate001',
      companyId: 'company003',
      jobTitle: 'Applied AI Engineer',
      candidateName: 'Joel',
      status: ApplicationStatus.submitted,
      appliedAt: DateTime.now().subtract(const Duration(days: 1)),
      dueAt: DateTime.now().add(const Duration(days: 2)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.screen),
        itemCount: _demoApplications.length,
        separatorBuilder: (_, _) =>
            const SizedBox(height: AppSpacing.m),
        itemBuilder: (context, index) {
          final application = _demoApplications[index];

          return _ApplicationCard(application: application);
        },
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final Application application;

  const _ApplicationCard({required this.application});

  @override
  Widget build(BuildContext context) {
    final expired = application.dueAt!.isBefore(DateTime.now());

final String statusLabel;
final Color statusColor;

if (application.status == ApplicationStatus.graded) {
  statusLabel = 'GRADED';
  statusColor = AppColors.emerald;
} else if (application.status == ApplicationStatus.submitted) {
  statusLabel = 'UNDER AI REVIEW';
  statusColor = AppColors.amber;
} else if (expired) {
  statusLabel = 'TIME EXPIRED';
  statusColor = AppColors.red;
} else {
  statusLabel = 'IN PROGRESS';
  statusColor = AppColors.amber;
}
    final remaining = application.dueAt!.difference(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              application.jobTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              application.companyId == 'company002'
                  ? 'NexaCloud'
                  : 'QuantAI',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.m),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  application.status == ApplicationStatus.graded
                ? 'Completed'
                : application.status == ApplicationStatus.submitted
                    ? 'Awaiting review'
                    : expired
                        ? 'Time expired'
                    : remaining.inDays > 0
                        ? '${remaining.inDays} ${remaining.inDays == 1 ? 'day' : 'days'} remaining'
                        : '${remaining.inHours} ${remaining.inHours == 1 ? 'hour' : 'hours'} remaining',
                  style: TextStyle(
                    color: expired ? AppColors.red : AppColors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            const Divider(),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyProjectScreen(
                        application: application,
                      )
                    ),
                  );
                },
                child: const Text('View Project'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}